output "ssm_role" {
  description = "ARN of the IAM role assumed by SSM Automation which allows to execute shutdown schedule."
  value       = aws_iam_role.ec2_scheduler_automation_role.arn
}

output "event_role" {
  description = "ARN of the IAM role assumed by AWS events to start SSM Automation in order to execute shutdown schedule."
  value       = aws_iam_role.ec2_scheduler_event_role.arn
}