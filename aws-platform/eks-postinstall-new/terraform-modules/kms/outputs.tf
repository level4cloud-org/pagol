output "s3_key_arn" {
  description = "ARN of the KMS key for Kubernetes apps S3 buckets. An empty string is returned if the key doesn't exist."
  value       = try(aws_kms_key.k8s_s3[0].arn, "")
}

output "storage_key_arn" {
  description = "ARN of the KMS key for Kubernetes storage."
  value       = aws_kms_key.k8s_storage.arn
}