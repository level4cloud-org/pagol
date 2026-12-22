resource "aws_cloudwatch_event_rule" "catch_all" {
  name = var.environment_name == "prod" ? "capture-prod-hub-bus-events" : var.environment_name == "hml" ? "capture-hml-hub-bus-events" : "capture-dev-hub-bus-events"

  description = "Route events to event hub"

  event_pattern = jsonencode(
    {
      source = [
        var.environment_name == "prod" ? "prod.pagol.operations" : var.environment_name == "hml" ? "hml.pagol.operations" : "dev.pagol.operations"
      ]
    }
  )
}

resource "aws_cloudwatch_event_target" "sns_target" {
  rule      = aws_cloudwatch_event_rule.catch_all.name
  arn       = var.environment_name == "prod" ? "arn:aws:events:us-east-1:${var.shared_account_id}:event-bus/prod-hub-bus" : var.environment_name == "hml" ? "arn:aws:events:us-east-1:${var.shared_account_id}:event-bus/hml-hub-bus" : "arn:aws:events:us-east-1:${var.shared_account_id}:event-bus/dev-hub-bus"
  role_arn  = aws_iam_role.event_hub_access.arn

}