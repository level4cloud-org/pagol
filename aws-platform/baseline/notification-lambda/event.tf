resource "aws_cloudwatch_event_rule" "guardduty_event_rule" {
  name        = "GuardDutyEventRule"
  description = "Capture GuardDuty Findings"

  event_pattern = jsonencode({
    "detail" = {
      "severity" = [4, 4.1, 4.2, 4.3, 4.4, 4.5, 4.6, 4.7, 4.8, 4.9, 5, 5.1, 5.2, 5.3, 5.4, 5.5, 5.6, 5.7, 5.8, 5.9, 6, 6.1, 6.2, 6.3, 6.4, 6.5, 6.6, 6.7, 6.8, 6.9, 7, 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7, 7.8, 7.9, 8, 8.1, 8.2, 8.3, 8.4, 8.5, 8.6, 8.7, 8.8, 8.9]
    },
    "detail-type" = ["GuardDuty Finding"]
    "source"      = ["aws.guardduty"]
  })
}

resource "aws_cloudwatch_event_target" "guardduty_event_target" {
  rule      = aws_cloudwatch_event_rule.guardduty_event_rule.name
  target_id = "GuardDutyEventTarget"
  arn       = aws_lambda_function.notification_guardduty.arn
}

