resource "aws_kms_key" "s3_apps" {
  count               = length(local.workspace.s3) > 0 ? 1 : 0
  description         = "KMS for DYNAMODB"
  enable_key_rotation = true
}

resource "aws_kms_alias" "s3_apps" {
  count         = length(local.workspace.s3) > 0 ? 1 : 0
  target_key_id = aws_kms_key.s3_apps[0].arn
  name          = "alias/s3-apps"
}

module "s3" {
  for_each                      = { for s3 in try(local.workspace.s3, []) : s3.bucket => s3 }
  source                        = "./s3"
      
  region                        = local.workspace.aws_region
  account_id                    = local.workspace.aws_account_id

  bucket                        = each.value.bucket
  bucket_prefix                 = try(each.value.bucket_prefix, null)
  acl                           = try(each.value.acl, true)
  object_ownership              = try(each.value.object_ownership, "BucketOwnerEnforced")
  versioning_enabled            = each.value.versioning_enabled
  kms_master_key_id             = try(each.value.sse_algorithm, null) == "AES256" ? null : aws_kms_key.s3_apps[0].arn
  sse_algorithm                 = each.value.acl == "private" ? try(each.value.sse_algorithm, "aws:kms") : "AES256"
  cors_rule                     = try(each.value.cors_rule, [])
  life_cycle                    = each.value.life_cycle
  environment                   = local.workspace.environment_name
  policies                      = try(each.value.policies, [])
  public_access_block           = each.value.public_access_block
  eventbridge                   = try(each.value.eventbridge, false)
  trigger                       = try(each.value.trigger, [])
  s3_replication_configuration  = try(each.value.s3_replication_configuration, null)
}
