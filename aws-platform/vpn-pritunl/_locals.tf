locals {
  selected_domain_name     = (
    local.configuration.vpn.use_default_domain ? 
      local.configuration.vpn.domain : local.configuration.vpn.custom_domain
  )
  selected_certificate_arn = (
    local.configuration.vpn.use_default_certificate ? 
      data.terraform_remote_state.platform.outputs.certificates_arn.default : local.configuration.vpn.custom_certificate_arn
  )
}