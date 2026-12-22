resource "aws_cloudwatch_event_rule" "ec2_stop" {
  name                = "ec2-scheduler-${var.name}-stop"
  description         = "Stops EC2 instance on a schedule"
  schedule_expression = "cron(${var.cron_stop})"
}

resource "aws_cloudwatch_event_target" "ec2_stop" {
  arn   = "arn:aws:ssm:${var.aws_region}::automation-definition/AWS-StopEC2Instance:$DEFAULT"
  input = jsonencode(
    {
      AutomationAssumeRole = [
        var.ssm_role,
      ]
      InstanceId = [
        var.ec2_id,
      ]
    }
  )
  role_arn  = var.event_role
  rule      = aws_cloudwatch_event_rule.ec2_stop.name
  target_id = "ec2-scheduler-${var.name}-stop"
}

resource "aws_cloudwatch_event_rule" "ec2_start" {
  name                = "ec2-scheduler-${var.name}-start"
  description         = "Starts EC2 instance on a schedule"
  schedule_expression = "cron(${var.cron_start})"
}

resource "aws_cloudwatch_event_target" "ec2_start" {
  arn   = "arn:aws:ssm:${var.aws_region}::automation-definition/AWS-StartEC2Instance:$DEFAULT"
  input = jsonencode(
    {
      AutomationAssumeRole = [
        var.ssm_role,
      ]
      InstanceId = [
        var.ec2_id,
      ]
    }
  )
  role_arn  = var.event_role
  rule      = aws_cloudwatch_event_rule.ec2_start.name
  target_id = "ec2-scheduler-${var.name}-start"
}