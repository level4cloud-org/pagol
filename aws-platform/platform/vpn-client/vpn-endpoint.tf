locals {
  subnet_route = distinct(flatten([
    for subnet_id in var.subnet_ids : [
      for route in var.routes : {
        subnet_id = subnet_id
        route     = route
      }
    ]
  ]))
}

resource "aws_ec2_client_vpn_endpoint" "default" {
  description            = "${var.name}-Client-VPN"
  server_certificate_arn = var.acm_certificate
  client_cidr_block      = var.cidr
  split_tunnel           = var.split_tunnel
  dns_servers            = var.dns_servers
  self_service_portal    = var.self_service_portal
  vpn_port               = var.vpn_port
  session_timeout_hours  = var.session_timeout_hours

  authentication_options {
    type                           = "federated-authentication"
    saml_provider_arn              = aws_iam_saml_provider.client-vpn.arn
    self_service_saml_provider_arn = aws_iam_saml_provider.client-vpn-self-service.arn
  }

  connection_log_options {
    enabled               = var.connection_log_enabled
    cloudwatch_log_group  = var.cloudwatch_log_group
    cloudwatch_log_stream = null
  }

  tags = merge(
    var.tags,
    tomap({
      "Name"    = "${var.name}-Client-VPN",
      "EnvName" = var.name
    })
  )
}

# resource "aws_ec2_client_vpn_network_association" "default" {
#   count                  = length(var.subnet_ids)
#   client_vpn_endpoint_id = aws_ec2_client_vpn_endpoint.default.id
#   subnet_id              = element(var.subnet_ids, count.index)
#   security_groups        = [var.security_group_id == "" ? aws_security_group.default[0].id : var.security_group_id]
# }

resource "aws_ec2_client_vpn_authorization_rule" "all_groups" {
  count                  = var.authorize_all_groups ? length(var.allowed_cidr_ranges) : 0
  client_vpn_endpoint_id = aws_ec2_client_vpn_endpoint.default.id
  target_network_cidr    = var.allowed_cidr_ranges[count.index]
  authorize_all_groups   = var.authorize_all_groups
}

# resource "aws_ec2_client_vpn_authorization_rule" "specific_groups" {
#   count                  = length(var.allowed_access_groups)
#   client_vpn_endpoint_id = aws_ec2_client_vpn_endpoint.default.id
#   target_network_cidr    = element(var.allowed_cidr_ranges, count.index)
#   access_group_id        = var.allowed_access_groups[count.index % length(var.allowed_cidr_ranges)]
# }

resource "aws_ec2_client_vpn_authorization_rule" "specific_groups" {
  for_each               = { for rule in var.authorize_groups : rule.name => rule }
  description            = each.value.name
  client_vpn_endpoint_id = aws_ec2_client_vpn_endpoint.default.id
  target_network_cidr    = each.value.range
  access_group_id        = each.value.group
}

resource "aws_ec2_client_vpn_route" "route" {
  for_each = { for entry in local.subnet_route : "${entry.route}.${entry.subnet_id}" => entry if length(var.routes) > 0 }

  client_vpn_endpoint_id = aws_ec2_client_vpn_endpoint.default.id
  destination_cidr_block = each.value.route
  target_vpc_subnet_id   = each.value.subnet_id
}
