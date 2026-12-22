output "role" {
  value       = aws_iam_role.event_hub_access.arn
  description = "Event hub access role ARN"
}