module "lambda" {
  count               = try(local.workspace.lambda.enabled, false) ? 1 : 0
  source              = "./notification-lambda"
  webhook_teams = try(local.workspace.lambda.alarms.webhook_teams, "")
  webhook_google = try(local.workspace.lambda.alarms.webhook_google, "")
  slack_channel = try(local.workspace.lambda.alarms.slack_channel, "")
  slack_token = try(local.workspace.lambda.alarms.slack_token, "")
  endpoint_type = try(local.workspace.lambda.alarms.endpoint_type, "")

}
