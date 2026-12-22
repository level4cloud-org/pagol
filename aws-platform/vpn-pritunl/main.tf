module "pritunl" {
  source = "./terraform-modules/vpn-pritunl"

  name                = local.configuration.vpn.name
  instance_config     = local.configuration.vpn.instance_config
  private_subnet_ids  = try(data.terraform_remote_state.platform.outputs.private_subnet_ids, null)
  public_subnet_ids   = try(data.terraform_remote_state.platform.outputs.public_subnet_ids, null)
  vpc_id              = try(data.terraform_remote_state.platform.outputs.vpc_id, null)
  domain_name         = local.selected_domain_name
  certificate_arn     = local.selected_certificate_arn
  load_balance_config = local.configuration.vpn.load_balance_config
}
