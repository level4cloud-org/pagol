module "load_balancer" {
  for_each = { for lb in local.inputs.load_balancer : lb.name => lb }
  source   = "./terraform-modules/load-balancer"

  name                    = each.value.name
  hostnames               = try(each.value.hostnames, [])
  default_certificate_arn = each.value.default_certificate_arn #data.terraform_remote_state.stack["network"].outputs.certificates_arn.default
  load_balancer_type      = each.value.type
  internal                = each.value.internal
  create_security_group   = try(each.value.create_security_group, true)
  security_group_name     = each.value.name
  security_group_rules    = each.value.security_group_rules
  http_tcp_listeners      = each.value.http_tcp_listeners
  http_tcp_listener_rules = each.value.http_tcp_listener_rules
  https_listeners         = each.value.https_listeners
  https_listener_rules    = each.value.https_listener_rules
  target_groups           = each.value.target_groups
  vpc_id                  = module.network[0].vpc_id #try(data.terraform_remote_state.stack["network"].outputs.vpc_id, null)
  subnets                 = each.value.internal ? module.network[0].private_subnet_ids : module.network[0].public_subnet_ids #try(data.terraform_remote_state.stack["network"].outputs.public_subnet_ids, null)
}

# module "kms_ebs" {
#   count  = local.configuration.create_kms_for_ebs ? 1 : 0
#   source = "./terraform-modules/kms-ebs"
  
#   account_id = data.aws_caller_identity.current.account_id
# }

module "ec2_scheduler_roles" {
  source = "./terraform-modules/ec2/ec2-scheduler-roles"
}

module "ec2" {
  for_each = { for ec2 in local.inputs.ec2 : ec2.name => ec2 }
  source   = "./terraform-modules/ec2/ec2-instance"

  name                        = each.value.name
  instance_type               = each.value.instance_type
  ami                         = each.value.ami
  environment_name            = terraform.workspace
  aws_region                  = local.configuration.aws_region
  monitoring                  = try(each.value.monitoring, true)
  root_block_device           = each.value.root_block_device
  additional_block_device     = each.value.additional_block_device
  ebs_kms_key_id              = try(each.value.ebs_kms_key_id, "") # try(module.kms_ebs[0].key_arn, local.configuration.ebs_kms_key_id)
  create_ssh_key              = try(each.value.create_ssh_key, false)
  key_name                    = try(each.value.key_name, null) # if `create_key` is false
  create_iam_instance_profile = true
  iam_role_use_name_prefix    = false
  iam_role_name               = "${each.value.name}-ec2-role"
  iam_role_policies           = try(each.value.iam_role.managed_policies, [])
  iam_role_custom_policies    = try(each.value.iam_role.policies, [])
  associate_public_ip_address = false
  shutdown_schedule           = each.value.shutdown_schedule
  ssm_role                    = module.ec2_scheduler_roles.ssm_role
  event_role                  = module.ec2_scheduler_roles.event_role
  ingress_rules               = each.value.ingress_rules
  vpn_access                  = each.value.vpn_access
  vpn_security_group_id       = try(each.value.vpn_security_group_id, null) # try(data.terraform_remote_state.stack["vpn-pritunl"].outputs.security_group_id, null)
  hostnames                   = try(each.value.hostnames, [])
  internet_access             = each.value.internet_access
  user_data                   = try(each.value.user_data, "")
  vpc_id                      = module.network[0].vpc_id # try(data.terraform_remote_state.stack["network"].outputs.vpc_id, null)
  subnet_id                   = module.network[0].private_subnet_ids[0] # data.terraform_remote_state.stack["network"].outputs.private_subnet_ids[0]
  volume_tags                 = {"Backup": true}
  tags                        = try(each.value.tags, null)
}

module "acm_certificate" { #module "certificates" {
  for_each = { for certificate in local.configuration.certificates.regional : certificate.name => certificate }
  source   = "./terraform-modules/acm-certificates"

  domains           = each.value.domains
  hosted_zone_id    = try(aws_route53_zone.default[each.value.hosted_zone].zone_id, each.value.zone_id) #module.hosted_zones.public_zones_ids[each.value.hosted_zone]
  validation_method = "DNS"
  validate          = each.value.validate
}

module "acm_certificate_global" { #module "certificates_global" {
  for_each  = { for certificate in local.configuration.certificates.global : certificate.name => certificate }
  source    = "./terraform-modules/acm-certificates"
  
  domains           = each.value.domains
  hosted_zone_id    = try(aws_route53_zone.default[each.value.hosted_zone].zone_id, each.value.zone_id) #module.hosted_zones.public_zones_ids[each.value.hosted_zone]
  validation_method = "DNS"
  validate          = each.value.validate
}


module "cognito_user_pool" {
  for_each  = { for cognito in local.inputs.cognito : cognito.name => cognito }
  source    = "git::https://github.com/DNXLabs/terraform-aws-cognito.git"

  user_pool_name                   = each.value.name
  username_configuration           = try(each.value.username_configuration, null)
  alias_attributes                 = try(each.value.alias_attributes, null)
  username_attributes              = try(each.value.username_attributes, null)
  auto_verified_attributes         = try(each.value.auto_verified_attributes, [])
  sms_authentication_message       = try(each.value.sms_authentication_message, null)
  mfa_configuration                = try(each.value.mfa_configuration, "OFF")
  software_token_mfa_configuration = try(each.value.software_token_mfa_configuration, null)
  sms_configuration                = try(each.value.sms_configuration, null)
  admin_create_user_config         = try(each.value.admin_create_user_config, null)
  device_configuration             = try(each.value.device_configuration, null)
  email_configuration              = try(each.value.email_configuration, null)
  lambda_config                    = try(each.value.lambda_config, null)
  password_policy                  = try(each.value.password_policy, null)
  user_pool_add_ons                = try(each.value.user_pool_add_ons, null)
  verification_message_template    = try(each.value.verification_message_template, null)
  schemas                          = try(each.value.schemas, [])
  string_schemas                   = try(each.value.string_schemas, [])
  number_schemas                   = try(each.value.number_schemas, [])
  domain                           = try(each.value.domain, [])
  clients                          = try(each.value.clients, [])
  user_groups                      = try(each.value.user_groups, [])
  resource_servers                 = try(each.value.resource_servers, [])
  account_recovery_setting         = try(each.value.account_recovery_setting, null)
  identity_providers               = try(each.value.identity_providers, [])
  tags                             = try(each.value.tags, {})
}

module "lambda_power_tuning" {
  count      = try(local.configuration.create_lambda-power-tuning, false) ? 1 : 0
  source     = "./terraform-modules/lambda-power-tuning"
}
