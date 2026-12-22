resource "aws_s3_bucket" "logging"{
  bucket = "${var.org_name}-${var.env}-logging-${var.region}"
}

resource "aws_s3_bucket_server_side_encryption_configuration" "logging" {
  bucket = aws_s3_bucket.logging.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = var.bucket_kms_key_arn
      sse_algorithm     = "aws:kms"
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "logging" {
  bucket = aws_s3_bucket.logging.id

  rule {
    id      = "CLEAR"
    status  = "Enabled"

    expiration {
      days = var.logs_retention_in_days
    }

    noncurrent_version_expiration {
      noncurrent_days = var.logs_retention_in_days
    }
  }
}