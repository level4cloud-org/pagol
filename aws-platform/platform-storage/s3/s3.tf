resource "aws_s3_bucket" "s3" {
  bucket        = try(var.bucket, "")
  bucket_prefix = try(var.bucket_prefix, "")

  acl = var.acl == "private" ? "private" : null

  versioning {
    enabled = var.versioning_enabled
  }

  server_side_encryption_configuration {
    rule {
      bucket_key_enabled = var.acl == "private" ? "true" : null
      apply_server_side_encryption_by_default {
        kms_master_key_id = var.acl == "private" ? var.kms_master_key_id : null
        sse_algorithm     = var.sse_algorithm
      }
    }
  }

  dynamic "cors_rule" {
    for_each = var.cors_rule
    content {
      allowed_headers = cors_rule.value.allowed_headers
      allowed_methods = cors_rule.value.allowed_methods
      allowed_origins = cors_rule.value.allowed_origins
      expose_headers  = cors_rule.value.expose_headers
      max_age_seconds = cors_rule.value.max_age_seconds
    }
  }

  tags = {
    Name        = var.bucket
    Environment = var.environment
  }
}

resource "aws_s3_bucket_ownership_controls" "ownershiṕ" {
  bucket = aws_s3_bucket.s3.id

  rule {
    object_ownership = var.object_ownership
  }
}

resource "aws_s3_bucket_public_access_block" "s3" {
  bucket = aws_s3_bucket.s3.id

  block_public_acls       = try(var.public_access_block.block_public_acls, true)
  block_public_policy     = try(var.public_access_block.block_public_policy, true)
  ignore_public_acls      = try(var.public_access_block.ignore_public_acls, true)
  restrict_public_buckets = try(var.public_access_block.restrict_public_buckets, true)
}

resource "aws_s3_bucket_lifecycle_configuration" "lifecycle" {
  count  = var.life_cycle.enabled ? 1 : 0
  bucket = aws_s3_bucket.s3.id
  rule {
    id = var.life_cycle.id
    filter {
      prefix                   = var.life_cycle.prefix
      object_size_greater_than = try(var.life_cycle.object_size_greater_than, null)
      object_size_less_than    = try(var.life_cycle.object_size_less_than, null)
    }
    noncurrent_version_expiration {
      noncurrent_days           = var.life_cycle.noncurrent_days
      newer_noncurrent_versions = try(var.life_cycle.newer_noncurrent_versions, null)
    }
    status = var.life_cycle.status
  }
}

resource "aws_s3_bucket_policy" "policy" {
  count  = length(var.policies) > 0 ? 1 : 0
  bucket = aws_s3_bucket.s3.id
  policy = <<POLICY
  {
    "Version": "2012-10-17",
    "Statement": ${jsonencode(var.policies)}
  }
  POLICY
}

resource "aws_s3_bucket_acl" "s3" {
  count = var.acl == "private" ? 0 : 1
  depends_on = [
    aws_s3_bucket_ownership_controls.ownershiṕ,
    aws_s3_bucket_public_access_block.s3,
  ]

  bucket = aws_s3_bucket.s3.id
  acl    = var.acl
}

resource "aws_s3_bucket_notification" "bucket_notification" {
  count       = var.eventbridge ? 1 : 0
  bucket      = aws_s3_bucket.s3.id
  eventbridge = var.eventbridge
}

resource "aws_s3_bucket_notification" "aws-lambda-trigger-s3" { # Pull Request
  for_each  = { for trigger in var.trigger : trigger.lambda_name => trigger }
  bucket    = aws_s3_bucket.s3.id
  lambda_function {
    lambda_function_arn = format("arn:aws:lambda:%s:%s:function:%s",var.region, var.account_id, each.value.lambda_name)
    events              = each.value.events
  }
}

resource "aws_lambda_permission" "s3" {
  for_each      = { for trigger in var.trigger : trigger.lambda_name => trigger }
  statement_id  = "AllowS3Invoke"
  action        = "lambda:InvokeFunction"
  function_name = format("arn:aws:lambda:%s:%s:function:%s",var.region, var.account_id, each.value.lambda_name)
  principal     = "s3.amazonaws.com"
  source_arn    = format("arn:aws:s3:::%s",aws_s3_bucket.s3.id)
}
