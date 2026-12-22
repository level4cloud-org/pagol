module "sftp_transfer" {
  count                   = try(local.workspace.sftp.enabled, false) ? 1 : 0
  source                  = "./stfp-transfer"
  name                    = local.workspace.sftp.name
  identity_provider_type  = try(local.workspace.sftp.identity_provider_type, "SERVICE_MANAGED")
  protocols               = local.workspace.sftp.protocols
  domain                  = local.workspace.sftp.domain
  endpoint_type           = local.workspace.sftp.endpoint_type
  hostname_create         = try(local.workspace.sftp.hostname_create, false)
  zone_id                 = try(aws_route53_zone.default[local.workspace.sftp.hosted_zone].zone_id,"")
  hostname                = try(local.workspace.sftp.hostname, "")
  force_destroy           = local.workspace.sftp.force_destroy
  security_policy_name    = local.workspace.sftp.security_policy_name
  endpoint_details        = try(local.workspace.sftp.endpoint_details, [])
  logging_enabled         = local.workspace.sftp.logging_enabled
  users                   = local.workspace.sftp.users
  public_subnet_ids       = local.workspace.sftp.endpoint_details == [] ? null : slice(data.terraform_remote_state.stack["platform"].outputs.public_subnet_ids, 0, local.workspace.sftp.endpoint_details.number_of_subnets)
  vpc_id                  = data.terraform_remote_state.stack["platform"].outputs.vpc_id
  }
