resource "aws_kms_key" "codepipeline" {
  description = "KMS for codepipeline S3"
  enable_key_rotation = true
}

resource "aws_kms_alias" "name" {
  target_key_id = aws_kms_key.codepipeline.id
  name = "alias/codepipeline-s3"
}

module "codepipeline" {
  source                     = "./codepipeline"
  count                      = local.workspace.codepipeline.enabled ? 1 : 0
  repositories               = local.repositories
  org_name                   = local.workspace.org_name
  kms_key                    = aws_kms_key.codepipeline
  bucket_public_access_block = try(local.workspace.codepipeline.bucket_public_access_block, {})
  bucket_policy              = try(local.workspace.codepipeline.bucket_policy, {})
  # single_user  = true

  # connection_org_name = "adenot-dnx"
  # connection_arn      = "arn:aws:codestar-connections:ap-southeast-2:929366376816:connection/feab0c5d-2a1c-4747-9686-7368a7afcf5a"
}