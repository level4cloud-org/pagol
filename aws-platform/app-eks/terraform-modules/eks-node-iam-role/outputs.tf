output "arn" {
  description = "ARN of the IAM Role created."
  value       = aws_iam_role.this.arn
}

output "name" {
  description = "Name of the IAM Role created."
  value       = aws_iam_role.this.name
}