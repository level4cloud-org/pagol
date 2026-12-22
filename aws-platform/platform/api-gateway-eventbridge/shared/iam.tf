resource "aws_iam_role" "api_gw_event_bridge_role" {
  name = "api-gw-eventbridge-default-hub-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Sid    = ""
      Principal = {
        Service = "apigateway.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_policy" "event_bridge_put_events" {

  name = "api-gw-eventbridge-default-hub-putevents-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "events:PutEvents"
      Resource = ["arn:aws:events:${var.aws_region}:${data.aws_caller_identity.current.account_id}:event-bus/hml-hub-bus", 
      "arn:aws:events:${var.aws_region}:${data.aws_caller_identity.current.account_id}:event-bus/prod-hub-bus", "arn:aws:events:${var.aws_region}:${data.aws_caller_identity.current.account_id}:event-bus/dev-hub-bus",
      "arn:aws:events:${var.aws_region}:${data.aws_caller_identity.current.account_id}:event-bus/hml-blue-hub-bus"]
    }]
  })

}

resource "aws_iam_role_policy_attachment" "api_gw_policy" {
  role       = aws_iam_role.api_gw_event_bridge_role.name
  policy_arn = aws_iam_policy.event_bridge_put_events.arn
}
