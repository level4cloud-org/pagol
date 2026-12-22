# resource "aws_s3_bucket" "s3_destination" {
#   count         = var.s3_replication_configuration != null ? 1 : 0
#   provider = aws.us-east-2
#   bucket        = try(var.s3_replication_configuration.bucket_destination, "")
#   bucket_prefix = try(var.bucket_prefix, "")

#   acl = var.acl == "private" ? "private" : null

#   versioning {
#     enabled = var.versioning_enabled
#   }

#   server_side_encryption_configuration {
#     rule {
#       bucket_key_enabled = var.acl == "private" ? "true" : null
#       apply_server_side_encryption_by_default {
#         kms_master_key_id = var.acl == "private" ? var.kms_master_key_id : null
#         sse_algorithm     = var.acl == "private" ? "aws:kms" : "AES256"
#       }
#     }
#   }

#   dynamic "cors_rule" {
#     for_each = var.cors_rule
#     content {
#       allowed_headers = cors_rule.value.allowed_headers
#       allowed_methods = cors_rule.value.allowed_methods
#       allowed_origins = cors_rule.value.allowed_origins
#       expose_headers  = cors_rule.value.expose_headers
#       max_age_seconds = cors_rule.value.max_age_seconds
#     }
#   }

#   tags = {
#     Name        = var.bucket
#     Environment = var.environment
#   }
# }

# resource "aws_s3_bucket_ownership_controls" "ownership_destination" {
#   count         = var.s3_replication_configuration != null ? 1 : 0
#   provider = aws.us-east-2
#   bucket        = aws_s3_bucket.s3_destination.id

#   rule {
#     object_ownership = var.acl == "private" ? "BucketOwnerEnforced" : "BucketOwnerPreferred"
#   }
# }

# resource "aws_s3_bucket_public_access_block" "s3_destination" {
#   count         = var.s3_replication_configuration != null ? 1 : 0
#   provider = aws.us-east-2
#   bucket        = aws_s3_bucket.s3_destination.id

#   block_public_acls       = try(var.public_access_block.block_public_acls, true)
#   block_public_policy     = try(var.public_access_block.block_public_policy, true)
#   ignore_public_acls      = try(var.public_access_block.ignore_public_acls, true)
#   restrict_public_buckets = try(var.public_access_block.restrict_public_buckets, true)
# }

# resource "aws_s3_bucket_lifecycle_configuration" "lifecycle_destination" {
#   count     = var.life_cycle.enabled && var.s3_replication_configuration != null ? 1 : 0
#   provider = aws.us-east-2
  
#   bucket = aws_s3_bucket.s3_destination.id
#   rule {
#     id = var.life_cycle.id
#     filter {
#       prefix                   = var.life_cycle.prefix
#       object_size_greater_than = try(var.life_cycle.object_size_greater_than, null)
#       object_size_less_than    = try(var.life_cycle.object_size_less_than, null)
#     }
#     noncurrent_version_expiration {
#       noncurrent_days           = var.life_cycle.noncurrent_days
#       newer_noncurrent_versions = try(var.life_cycle.newer_noncurrent_versions, null)
#     }
#     status = var.life_cycle.status
#   }
# }

# resource "aws_s3_bucket_policy" "policy_destination" {
#   count     = length(var.s3_replication_configuration.policies) > 0 && var.s3_replication_configuration != null ? 1 : 0
#   provider = aws.us-east-2
#   bucket    = aws_s3_bucket.s3_destination.id
#   policy    = <<POLICY
#   {
#     "Version": "2012-10-17",
#     "Statement": ${jsonencode(var.policies)}
#   }
#   POLICY
# }

# resource "aws_s3_bucket_acl" "s3_destination" {
#   count = var.acl == "private" && var.s3_replication_configuration != null ? 0 : 1
#   provider = aws.us-east-2
#   depends_on = [
#     aws_s3_bucket_ownership_controls.ownershiṕ,
#     aws_s3_bucket_public_access_block.s3,
#   ]

#   bucket = aws_s3_bucket.s3_destination.id
#   acl    = var.acl
# }

# resource "aws_s3_bucket_notification" "bucket_notification" {
#   count       = var.eventbridge ? 1 : 0
#   bucket      = aws_s3_bucket.s3_destination.id
#   eventbridge = var.eventbridge
# }

# resource "aws_s3_bucket_notification" "aws-lambda-trigger-s3" { # Pull Request
#   for_each  = { for trigger in var.trigger : trigger.lambda_name => trigger }
#   bucket    = aws_s3_bucket.s3_destination.id
#   lambda_function {
#     lambda_function_arn = format("arn:aws:lambda:%s:%s:function:%s",var.region, var.account_id, each.value.lambda_name)
#     events              = each.value.events
#   }
# }

# resource "aws_lambda_permission" "s3" {
#   for_each      = { for trigger in var.trigger : trigger.lambda_name => trigger }
#   statement_id  = "AllowS3Invoke"
#   action        = "lambda:InvokeFunction"
#   function_name = format("arn:aws:lambda:%s:%s:function:%s",var.region, var.account_id, each.value.lambda_name)
#   principal     = "s3.amazonaws.com"
#   source_arn    = format("arn:aws:s3:::%s",aws_s3_bucket.s3.id)
# }

# # S3 Bucket Replication Configuration

# data "aws_iam_policy_document" "assume_role" {
#   statement {
#     effect = "Allow"

#     principals {
#       type        = "Service"
#       identifiers = ["s3.amazonaws.com"]
#     }

#     actions = ["sts:AssumeRole"]
#   }
# }

# resource "aws_iam_role" "us-east-1-replication" {
#   name               = "s3-us-east-1-replication-role"
#   assume_role_policy = data.aws_iam_policy_document.assume_role.json
# }

# data "aws_iam_policy_document" "us-east-1-replication" {
#   statement {
#     effect = "Allow"

#     actions = [
#       "s3:GetReplicationConfiguration",
#       "s3:ListBucket",
#     ]

#     resources = [aws_s3_bucket.s3.arn]
#   }

#   statement {
#     effect = "Allow"

#     actions = [
#       "s3:GetObjectVersionForReplication",
#       "s3:GetObjectVersionAcl",
#       "s3:GetObjectVersionTagging",
#     ]

#     resources = ["${aws_s3_bucket.s3.arn}/*"]
#   }

#   statement {
#     effect = "Allow"

#     actions = [
#       "s3:ReplicateObject",
#       "s3:ReplicateDelete",
#       "s3:ReplicateTags",
#     ]

#     resources = ["${aws_s3_bucket.destination.arn}/*"]
#   }
# }

# resource "aws_iam_policy" "replication" {
#   name   = "tf-iam-role-policy-replication-12345"
#   policy = data.aws_iam_policy_document.replication.json
# }

# resource "aws_iam_role_policy_attachment" "replication" {
#   role       = aws_iam_role.replication.name
#   policy_arn = aws_iam_policy.replication.arn
# }

# resource "aws_s3_bucket" "destination" {
#   bucket = "tf-test-bucket-destination-12345"
# }

# resource "aws_s3_bucket_versioning" "destination" {
#   bucket = aws_s3_bucket.destination.id
#   versioning_configuration {
#     status = "Enabled"
#   }
# }

# resource "aws_s3_bucket" "source" {
#   provider = aws.central
#   bucket   = "tf-test-bucket-source-12345"
# }

# resource "aws_s3_bucket_acl" "source_bucket_acl" {
#   provider = aws.central

#   bucket = aws_s3_bucket.source.id
#   acl    = "private"
# }

# resource "aws_s3_bucket_versioning" "source" {
#   provider = aws.central

#   bucket = aws_s3_bucket.source.id
#   versioning_configuration {
#     status = "Enabled"
#   }
# }

# resource "aws_s3_bucket_replication_configuration" "replication" {
#   provider = aws.central
#   # Must have bucket versioning enabled first
#   depends_on = [aws_s3_bucket_versioning.source]

#   role   = aws_iam_role.replication.arn
#   bucket = aws_s3_bucket.source.id

#   rule {
#     id = "foobar"

#     filter {
#       prefix = "foo"
#     }

#     status = "Enabled"

#     destination {
#       bucket        = aws_s3_bucket.destination.arn
#       storage_class = "STANDARD"
#     }
#   }
# }
