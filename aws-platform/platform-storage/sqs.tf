resource "aws_kms_key" "sqs" {
  count               = length(local.workspace.sqs) > 0 ? 1 : 0
  description         = "KMS for SQS"
  enable_key_rotation = true
  policy              = <<POLICY
  {
    "Version": "2012-10-17",
    "Statement": ${jsonencode(local.workspace.sqs_kms_policies)}
  }
  POLICY
}

resource "aws_kms_alias" "sqs" {
  count         = length(local.workspace.sqs) > 0 ? 1 : 0
  target_key_id = aws_kms_key.sqs[0].id
  name          = "alias/sqs-apps"
}

module "sqs" {
  for_each                    = { for sqs in local.workspace.sqs : sqs.name => sqs }
  aws_account                 = local.workspace.aws_account_id
  aws_region                  = local.workspace.aws_region
  source                      = "./sqs"
  name                        = each.value.name
  fifo_queue                  = try(each.value.fifo, false)
  content_based_deduplication = try(each.value.ContentBasedDeduplication, null)
  kms_key                     = aws_kms_key.sqs[0].arn
  policy                      = each.value.policy
  sns_subscribers             = each.value.sns_subscribers
  visibility_timeout_seconds  = try(each.value.VisibilityTimeout, 30)
  enable_lambda_trigger       = try(each.value.lambda_trigger.enabled, false)
  lambda_function_name        = try(each.value.lambda_trigger.lambda_function_name, "")
  environment                 = local.workspace.environment_name
  sqs_dlq                     = each.value.sqs_dlq
}
