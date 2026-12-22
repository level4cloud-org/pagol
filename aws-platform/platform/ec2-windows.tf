module "ec2-windows" {
  for_each                = { for ec2 in local.workspace.ec2 : ec2.name => ec2 }
  source                  = "./ec2-windows"

  name                    = each.value.name
  environment_name        = local.workspace.environment_name
  account_name            = local.workspace.account_name

  ami_id                  = try(each.value.ami_id, "")
  instance_name           = try(each.value.instance_name, null)
  instance_type           = try(each.value.instance_type, "t3.medium")
  root_volume_size        = try(each.value.volume_size, 30)
  kms_key                 = try(each.value.kms_key, null)

  vpc_id                  = module.network[0].vpc_id
  subnet_id               = module.network[0].private_subnet_ids[0]
  cidr_blocks             = each.value.enable_default_ingress ? concat(module.network[0].private_subnet_cidrs, try(each.value.cidr_blocks, [])) : each.value.cidr_blocks
  ingress_rules           = try(each.value.ingress_rules, [])
  ssm_enabled             = each.value.ssm
  zone_id                 = try(aws_route53_zone.default[each.value.hosted_zone].zone_id,"")
  hostname_create         = try(each.value.hostname_create, false)
  hostname                = try(each.value.hostname, "")
  hostname_list_create    = try(each.value.hostname_list_create, false)
  hostname_list           = try(each.value.hostname_list, [])
  tags                    = each.value.tags
  ingress_ports_tcp       = try(each.value.ports_tcp, [])
  ingress_ports_udp       = try(each.value.ports_udp, [])
  ingress_ports_tcp_range = try(each.value.ports_tcp_range, [])
  userdata                = try(each.value.userdata, "")
  operation_system        = each.value.operation_system
  disable_api_termination = try(each.value.termination_protection, false)
  source_dest_check       = try(each.value.source_dest_check, true)
  custom_roles            = try(each.value.custom_roles, null)
  volume_delete_on_termination = try(each.value.volume_delete_on_termination, true)
}

# data "aws_ami" "windows" {
#   most_recent = true

#   filter {
#     name = "name"
#     values = [ "${var.distro}-English-Full-Base-*" ]
#   }

#   filter {
#     name = "virtualization-type"
#     values = [ "hvm" ]
#   }

#   owners = [ "amazon" ]
# }
