module "api_gateway" {
  for_each = { for api in local.inputs.api_gateway : api.name => api }
  source   = "./terraform-modules/api-gateway"
  
  name                         = each.value.name
  api_type                     = each.value.type
  # api_description	             = try(each.value.description, null)
  api_id                       = try(each.value.api_id, null) # Pull Request
  stage                        = try(each.value.stage, null) # Pull Request
  create_dns_record            = try(each.value.create_dns_record, false)
  # open_api_file                = file("${path.module}${each.value.filename}")
  default_certificate_arn      = each.value.default_certificate_arn #data.terraform_remote_state.stack["network"].outputs.certificates_arn.default
  domains                      = try(each.value.domains, [])
  create_domain                = try(each.value.create_domain, true)
  # vpc_id                       = try(data.terraform_remote_state.stack["network"].outputs.vpc_id, null)
  # private_subnet_ids           = try(data.terraform_remote_state.stack["network"].outputs.private_subnet_ids, null)
  # environment_name             = try(each.value.stage_name, terraform.workspace)
  # endpoint_type                = each.value.endpoint_type
  # disable_execute_api_endpoint = try(each.value.disable_execute_api_endpoint, false)
}
