resource "aws_cloudwatch_event_rule" "securityhub" {
  name_prefix   = "SecurityHubFindings"
  description   = "Captures SecurityHub New Findings"
  event_pattern = <<PATTERN
{
  "detail-type": [
    "Security Hub Findings - Imported"
  ],
  "source": [
    "aws.securityhub"
  ],
  "detail": {
    "findings": {
      "ProductFields": {
        "aws/securityhub/ProductName": ["GuardDuty"]
      },
      "Severity": {
        "Label": ["HIGH", "CRITICAL"]
      },
      "Workflow": {
        "Status": [
          "NEW"
        ]
      }
    }
  }
}
PATTERN
}


resource "aws_cloudwatch_event_target" "securityhub" {
  rule      = aws_cloudwatch_event_rule.securityhub.name
  arn       = aws_lambda_function.notification_securityhub.arn
}

