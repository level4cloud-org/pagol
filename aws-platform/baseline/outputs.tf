output "bucket_logging_name" {
  description = "Name of the S3 Bucket created for storing logs."
  value       = module.bucket_logging.bucket_name
}