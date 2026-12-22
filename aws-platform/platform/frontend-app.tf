data "aws_route53_zone" "frontend_apps_zone" {
  for_each = {for zone in local.workspace.domain.zones : zone.route53_domain => zone if zone.private == false}
  name         = each.value.route53_domain
  depends_on  = [aws_route53_zone.default] 
}

resource "aws_route53_record" "root" {
  for_each = { for s3 in local.workspace.frontend.s3 : s3.name => s3 if try(s3.website.enabled, false) }
  zone_id = data.aws_route53_zone.frontend_apps_zone[each.value.website.hosted_zone].id
  name = each.value.website.hostname
  type = "A"

  alias {
    name    = aws_s3_bucket.frontend_app[each.value.name].website_domain 
    zone_id = aws_s3_bucket.frontend_app[each.value.name].hosted_zone_id
    evaluate_target_health = false
    
  }
}

resource "aws_s3_bucket" "frontend_app" {
  for_each = { for s3 in local.workspace.frontend.s3 : s3.name => s3 }

  bucket_prefix = try(each.value.use_bucket_prefix, false) ? "${each.value.name}-${each.value.environment_name}" : null
  bucket        = try(each.value.use_bucket_prefix, false) ? null : "${each.value.name}${each.value.environment_name == "" ? "":"-"}${try(each.value.environment_name, "")}"
  acl           = try(each.value.acl, "private")

  dynamic "website" {
    for_each = { for s3 in local.workspace.frontend.s3 : s3.name => s3 if try(s3.website.enabled, false) }
    content {
      index_document = try(each.value.website.index_document, "index.html")
      error_document = try(each.value.website.error_document, "404.html")
    }
  }

  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        kms_master_key_id = try(each.value.kms_key_arn, "")
        sse_algorithm     = try(each.value.sse_algorithm, "AES256")
      }
    }
  }
  # logging {
  #   target_bucket = try(aws_s3_bucket.frontend_app[each.value.bucket_log].id, "")
  #   target_prefix = try(aws_s3_bucket.frontend_app[each.value.bucket_prefix].id, "")
  # }

  dynamic "cors_rule" {
    for_each = each.value.cors_rule
    content {
      allowed_headers = try(cors_rule.value.allowed_headers, ["*"])
      allowed_methods = try(cors_rule.value.allowed_methods, ["HEAD", "GET", "PUT", "POST", "DELETE"])
      allowed_origins = try(cors_rule.value.allowed_origins, ["*"])
      expose_headers  = try(cors_rule.value.expose_headers, [])
      max_age_seconds = try(cors_rule.value.max_age_seconds, 3000)
    }
  }

  lifecycle {
    ignore_changes = [logging, lifecycle_rule, server_side_encryption_configuration]
  }
}

resource "aws_kms_key" "frontend_app_key" {
  for_each = { for s3 in local.workspace.frontend.s3 : s3.name => s3 if try(s3.encryption, false) }
  enable_key_rotation = true
  description = "s3-${local.workspace.environment_name}-${each.value.name}"
}

resource "aws_kms_alias" "frontend_app_key_alias" {
  for_each = { for s3 in local.workspace.frontend.s3 : s3.name => s3 if try(s3.encryption, false) }

  name          = "alias/s3-${local.workspace.environment_name}-${each.value.name}"
  target_key_id = aws_kms_key.frontend_app_key[each.key].id
}

resource "aws_s3_bucket_server_side_encryption_configuration" "frontend_app_encryption" {
  for_each = { for s3 in local.workspace.frontend.s3 : s3.name => s3 if try(s3.encryption, false) }

  bucket = aws_s3_bucket.frontend_app[each.key].id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.frontend_app_key[each.key].arn
      sse_algorithm     = "aws:kms"
    }
  }
}

# Criptografia do lado do servidor do tipo SSE-S3 
# Utilizado nos buckets integrados ao CloudFront via OAI
resource "aws_s3_bucket_server_side_encryption_configuration" "frontend_app_sse_s3_encryption" {
  for_each = { for s3 in local.workspace.frontend.s3 : s3.name => s3 if try(s3.sse_s3_encryption, false) }

  bucket = aws_s3_bucket.frontend_app[each.key].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "s3" {
  for_each = { for s3 in local.workspace.frontend.s3 : s3.name => s3 }
  
  bucket = aws_s3_bucket.frontend_app[each.key].id

  block_public_acls       = try(each.value.public_access_block.block_public_acls, true)
  block_public_policy     = try(each.value.public_access_block.block_public_policy, true)
  ignore_public_acls      = try(each.value.public_access_block.ignore_public_acls, true)
  restrict_public_buckets = try(each.value.public_access_block.restrict_public_buckets, true)
}

resource "aws_s3_bucket_policy" "s3" {
  for_each = { for s3 in local.workspace.frontend.s3 : s3.name => s3 }

  bucket = aws_s3_bucket.frontend_app[each.key].id
  
  policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": ${jsonencode(each.value.policies)}
}
POLICY
}

resource "aws_s3_bucket_versioning" "frontend_app_version" {
  for_each = { for s3 in local.workspace.frontend.s3 : s3.name => s3 if try(s3.versioning, false) }

  bucket = aws_s3_bucket.frontend_app[each.key].id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "frontend_app_version_lifecycle" {
  for_each = { for s3 in local.workspace.frontend.s3 : s3.name => s3 if try(s3.version_lifecycle, false) }

  depends_on = [aws_s3_bucket_versioning.frontend_app_version]

  bucket = aws_s3_bucket.frontend_app[each.key].id

  rule {
    id = "bucket-version-lifecycle"

    filter {
      prefix = try(each.value.lifecycle_prefix, "")
    }

    noncurrent_version_expiration {
      noncurrent_days = try(each.value.lifecycle_days, 180)
    }

    status = "Enabled"

  }
}

resource "aws_iam_policy" "ecs_to_frontend_app_policy" {
  for_each = { for s3 in local.workspace.frontend.s3 : s3.name => s3 if try(s3.ecs_access, false) }

  name = "ecs-to-${aws_s3_bucket.frontend_app[each.key].id}-policy"

  policy = <<EOF
{
  "Version":"2012-10-17",
  "Statement":[
    {
      "Effect":"Allow",
      "Action": "s3:ListAllMyBuckets",
      "Resource":"*"
    },
    {
      "Effect":"Allow",
      "Action":[
        "kms:GenerateDataKey",
        "kms:Decrypt",
        "s3:ListBucket","s3:GetBucketLocation"
        ],
      "Resource":[
        "arn:aws:s3:::${aws_s3_bucket.frontend_app[each.key].id}",
        "${aws_kms_key.frontend_app_key[each.key].arn}"
        ]
    },
    {
      "Effect":"Allow",
      "Action":[
        "s3:PutObject",
        "s3:PutObjectAcl",
        "s3:GetObject",
        "s3:GetObjectAcl",
        "s3:DeleteObject"
      ],
      "Resource":"arn:aws:s3:::${aws_s3_bucket.frontend_app[each.key].id}/*"
    }    
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "name" {
  for_each = { for s3 in local.workspace.frontend.s3 : s3.name => s3 if try(s3.ecs_access, false) }

  role       = module.ecs_cluster[each.value.cluster_name].ecs_task_iam_role_name
  policy_arn = aws_iam_policy.ecs_to_frontend_app_policy[each.key].arn
}

module "frontend_app" {
  for_each = { for cf in local.workspace.frontend.cf : cf.name => cf }
  source   = "git::https://github.com/DNXLabs/terraform-aws-static-app.git?ref=2.4.0"

  name                                   = "${each.value.name}-${each.value.environment_name}"
  s3_bucket_id                           = aws_s3_bucket.frontend_app[each.value.bucket].id
  hostnames                              = each.value.hostnames
  hostname_create                        = each.value.hostname_create
  certificate_arn                        = can(each.value.certificate) ? try(module.acm_certificate[each.value.certificate].arn, each.value.certificate) : ""
  hosted_zone                            = each.value.hosted_zone
  default_cache_behavior_forward_headers = try(each.value.forward_headers, null)
  lambda_edge                            = each.value.lambda_edge
}
