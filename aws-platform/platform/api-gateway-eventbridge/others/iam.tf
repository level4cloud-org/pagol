resource "aws_iam_role_policy" "event_hub_access" {
  name = "event-bridge-to-hub-bus-policy"
  role = aws_iam_role.event_hub_access.id

  # Terraform's "jsonencode" function converts a
  # Terraform expression result to valid JSON syntax.
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "events:PutEvents",
        ]
        Effect   = "Allow"
        Resource = ["arn:aws:events:us-east-1:${var.aws_account_id}:event-bus/default", var.environment_name == "prod" ? "arn:aws:events:us-east-1:${var.shared_account_id}:event-bus/prod-hub-bus" : var.environment_name == "hml" ? "arn:aws:events:us-east-1:${var.shared_account_id}:event-bus/hml-hub-bus" : "arn:aws:events:us-east-1:${var.shared_account_id}:event-bus/dev-hub-bus"]
        # Resource = ["arn:aws:events:us-east-1:${var.aws_account_id}:event-bus/default", var.environment_name == "prod" ? "arn:aws:events:us-east-1:${var.shared_account_id}:event-bus/prod-hub-bus" : "arn:aws:events:us-east-1:${var.shared_account_id}:event-bus/hml-hub-bus"]
      },
    ]
  })
}

resource "aws_iam_role" "event_hub_access" {
  name = "event-bridge-to-hub-bus"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = ["events.amazonaws.com", "apigateway.amazonaws.com"]
        }
      },
    ]
  }) 
}