module "lambda_trigger" {
  for_each        = { for lambda_trigger in try(local.workspace.lambda_config.trigger, []) : lambda_trigger.name => lambda_trigger }
  source          = "./lambda_config/trigger"

  region          = local.workspace.aws_region

  account_id      = local.workspace.aws_account_id

  name            = each.value.name
  resource        = each.value.resource
  lambda_name     = each.value.lambda_name

  # bucket_name     = each.value.resource != "s3" ? null : each.value.bucket_name
  # events          = each.value.resource != "s3" ? null : each.value.events
  
  rule_name       = each.value.resource != "eventbridge" ? null : each.value.rule_name

  sqs_name        = each.value.resource != "sqs" ? null : each.value.sqs_name

  batch_size      = try(each.value.batch_size, 10)

  batch_window    = try(each.value.batch_window, 0)

  max_concurrency = try(each.value.max_concurrency, null)
}

module "lambda_policy" {
  for_each        = { for lambda_policy in try(local.workspace.lambda_config.policy, []) : lambda_policy.name => lambda_policy }
  source          = "./lambda_config/policy"

  region          = local.workspace.aws_region

  account_id      = local.workspace.aws_account_id

  name            = each.value.name
  action          = each.value.action
  lambda_name     = each.value.lambda_name
  principal       = each.value.principal
  # source_account  = each.value.source_account
}