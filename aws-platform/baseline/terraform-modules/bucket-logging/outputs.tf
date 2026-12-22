output "bucket_name" {
  description = "Name of the S3 bucket used for storing logs from another buckets."
  value       = aws_s3_bucket.logging.id
}

output "bucket_arn" {
  description = "The Amazon Resource Name (ARN) of the S3 bucket used for storing logs from another buckets."
  value       = aws_s3_bucket.logging.arn
}