resource "aws_kms_key" "sqs_key" {
  description = "alias/sqs"
  enable_key_rotation = true
}

resource "aws_kms_alias" "sqs_alias" {
  name          = "alias/sqs"
  target_key_id = aws_kms_key.sqs_key.key_id
}

module "event_hub_shared" {
  count = (local.workspace.event_hub.enabled) && (local.workspace.account_name == "shared-services") ? 1 : 0

  source = "./api-gateway-eventbridge/shared"

  aws_account_id            = local.workspace.aws_account_id
  aws_region                = local.workspace.aws_region
  org_id                    = local.workspace.org_id
  cloudwatch_logs_export    = try(local.workspace.event_hub.cloudwatch_logs_export, false)
  cloudwatch_logs_retention = try(local.workspace.event_hub.cloudwatch_logs_retention, 90)
}

module "event_hub_others" {
  count = (local.workspace.event_hub.enabled) && (local.workspace.account_name != "shared-services") ? 1 : 0

  source = "./api-gateway-eventbridge/others"

  environment_name  = local.workspace.environment_name
  aws_region        = local.workspace.aws_region
  shared_account_id = local.workspace.shared_account_id
  aws_account_id    = local.workspace.aws_account_id
}