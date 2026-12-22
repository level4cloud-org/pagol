output "kms_key_arn" {
  description = "ARN of the KMS Key for the bucket where logs will be stored."
  value       = aws_kms_key.logging.arn
}