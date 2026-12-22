module "eventbridge" {
  source = "./eventbridge" # "git::https://github.com/DNXLabs/terraform-aws-eventbridge?ref=pcy-0.0.1"

  create = try(local.workspace.eventbridge.enabled, true)
  create_bus = false

  create_role = false
  #role_name = try(local.workspace.eventbridge.role_name, "")

  # attach_cloudwatch_policy = true
  # cloudwatch_target_arns = try(local.workspace.eventbridge.cloudwatch_target_arns, null)

  # attach_lambda_policy = true
  # lambda_target_arns = try(local.workspace.eventbridge.lambda_target_arns, null)

  # create_rules = local.workspace.eventbridge.enabled == true ? true : false
  rules = try(local.workspace.eventbridge.rules, {})
  
  # create_targets = local.workspace.eventbridge.enabled == true ? true : false
  targets = try(local.workspace.eventbridge.targets, {})

  tags = {
    Terraform = "true"
  }
}

data "aws_iam_policy_document" "log_policy" {
  statement {
    sid = "TrustEventsToStoreLogEvents"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]

    principals {
      identifiers = ["events.amazonaws.com", "delivery.logs.amazonaws.com"]
      type        = "Service"
    }

    resources = [
      "arn:aws:logs:${local.workspace.aws_region}:${local.workspace.aws_account_id}:log-group:/aws/events/*:*"
    ]
  }
}

resource "aws_cloudwatch_log_resource_policy" "eventbridge" {
  count = try(local.workspace.eventbridge.enabled, true) ? 1 : 0
  policy_document = data.aws_iam_policy_document.log_policy.json
  policy_name     = "TrustEventsToStoreLogEvents"
}