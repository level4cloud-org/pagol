module "vpn_client" {
  source = "./vpn-client"
  count  = local.workspace.vpn_client.enabled ? 1 : 0

  name = local.workspace.org_name
  cidr = "172.16.0.0/22"

  vpc_id     = module.network[0].vpc_id
  subnet_ids = module.network[0].private_subnet_ids
  self_service_portal = try(local.workspace.vpn_client.self_service_portal, "enabled")
  allowed_access_groups = try(local.workspace.vpn_client.allowed_access_groups, [])
  allowed_cidr_ranges   = try(local.workspace.vpn_client.allowed_cidr_ranges, ["0.0.0.0/0"])
  authorize_all_groups  = try(local.workspace.vpn_client.authorize_all_groups, true)

  authorize_groups = try(local.workspace.vpn_client.allowed_groups, [])

  routes = try(local.workspace.vpn_client.routes, [])

  acm_certificate = module.acm_certificate["default"].arn

  dns_servers = try(local.workspace.vpn_client.dns_servers, [])

  vpn_port = try(local.workspace.vpn_client.vpn_port, 443)

  session_timeout_hours = try(local.workspace.vpn_client.session_timeout_hours, 24)

  connection_log_enabled = try(local.workspace.vpn_client.connection_log_options.enabled, false)
  cloudwatch_log_group = try(local.workspace.vpn_client.connection_log_options.cloudwatch_log_group, "")
}
