variable "region" {
  description = "AWS Region."
  type        = string
}

variable "org_name" {
  description = "Organization name."
  type        = string
}

variable "logs_retention_in_days" {
  description = "Expiration period in days for both current and noncurrent versions of the files from S3 bucket."
  type        = number
}

variable "bucket_kms_key_arn" {
  description = "KMS Key ARN to encrypt S3 Bucket."
  type        = string
}

variable "env" {
  description = "Environment."
  type        = string
}