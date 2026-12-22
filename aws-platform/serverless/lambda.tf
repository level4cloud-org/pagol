module "lambda" {
  for_each             = { for lambda in try(local.workspace.lambdas, []) : lambda.name => lambda }
  source               = "./lambda"
  function_name        = each.value.name
  filename             = try(each.value.filename, null)
  s3_bucket            = try(each.value.s3_bucket, null)
  description          = each.value.description
  s3_key               = try(each.value.s3_key, null)
  s3_object_version    = try(each.value.s3_object_version, null)
  handler              = try(each.value.handler, null)
  layers               = try(each.value.layers, [])
  publish              = each.value.publish
  enable_outgoing_traffic = try(each.value.enable_outgoing_traffic, false)
  timeout              = each.value.timeout
  image_uri            = try(each.value.image_uri, null)
  package_type         = try(each.value.package_type, null)
  runtime              = try(each.value.runtime, null)
  memory_size          = each.value.memory_size
  vpc_id               = each.value.enable_subnet ? data.aws_vpc.selected.id : null
  subnets_id           = each.value.enable_subnet ? data.aws_subnets.private.ids : []
  environment          = try(each.value.environment, {})
  environment_name     = local.workspace.environment_name
  file_system_config   = try(each.value.file_system_config, [])
  retention_log_days   = each.value.retention_log_days
  policies_permissions = try(each.value.policies_permissions, null)
  region               = local.workspace.aws_region
  tracing_config_mode  = try(each.value.tracing_config_mode, "PassThrough")
  example              = try(each.value.example, null)
  source_code_hash     = try(each.value.source_code_hash, null)
  s3_trigger           = try(each.value.s3_trigger, [])
  service_principals   = try(each.value.service_principals, ["lambda.amazonaws.com"])
}
