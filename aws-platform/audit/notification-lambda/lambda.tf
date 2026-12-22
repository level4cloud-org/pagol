resource "aws_iam_role" "notification" {
  name_prefix = "notification"
  path        = "/service-role/"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = "sts:AssumeRole",
        Principal = {
          Service = "lambda.amazonaws.com"
        },
        Effect = "Allow",
        Sid    = ""
      }
    ]
  })

  managed_policy_arns = [
    "arn:aws:iam::aws:policy/AWSXrayWriteOnlyAccess",
    "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
  ]
}

resource "aws_iam_policy" "notification" {
  name_prefix = "cloudwatchfull-notf"
  path        = "/"
  description = "IAM policy for a lambda function"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action   = ["logs:CreateLogStream", "logs:PutLogEvents", "logs:CreateLogGroup", "cloudwatch:*"]
        Resource = ["arn:aws:logs:*:*:*", "arn:aws:cloudwatch:*:*:*"]
        Effect   = "Allow"
      }
    ]
  })
}

# resource "aws_iam_role_policy_attachment" "lambda_logs" {
#   role       = aws_iam_role.notification.name
#   policy_arn = aws_iam_policy.notification.arn
# }

resource "aws_lambda_function" "notification_securityhub" {
  filename      = "notification-lambda/lambda-notifications-aws.zip"
  function_name = var.lambda_function_name
  role          = aws_iam_role.notification.arn
  handler       = "lambda-notifications-aws.handler"
  runtime       = "nodejs14.x"
  source_code_hash = filebase64sha256("notification-lambda/lambda-notifications-aws.zip")
  memory_size = 256
  timeout     = 90

  environment {
    variables = {
      SNS_TOPIC_NAME_ALARM     = "NULL"
      SNS_TOPIC_NAME_ALARM_CSI = "CISAlarm"
      WEBHOOK_TEAMS            = var.webhook_teams
      WEBHOOK_GOOGLE           = var.webhook_google
      SLACK_CHANNEL            = var.slack_channel
      SLACK_TOKEN              = var.slack_token
      ENDPOINT_TYPE            = var.endpoint_type
    }
  }

  depends_on = [
    aws_iam_role.notification
  ]
}

resource "aws_lambda_permission" "invoke_lambda" {
  action = "lambda:InvokeFunction"
  function_name = var.lambda_function_name
  principal = "events.amazonaws.com"
  source_arn = aws_cloudwatch_event_rule.securityhub.arn
}
