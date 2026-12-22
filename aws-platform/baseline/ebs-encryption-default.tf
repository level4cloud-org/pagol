resource "aws_ebs_encryption_by_default" "default" {
  count   = try(local.workspace.ebs_encryption_by_default.enabled, false) ? 1 : 0
  enabled = true
}

resource "aws_kms_key" "ebs_key" {
  count               = try(local.workspace.ebs_encryption_by_default.custom_key, false) ? 1 : 0
  enable_key_rotation = true
  description         = "ebs"
}

resource "aws_kms_alias" "ebs_alias" {
  count         = try(local.workspace.ebs_encryption_by_default.custom_key, false) ? 1 : 0
  name          = "alias/ebs"
  target_key_id = aws_kms_key.ebs_key[0].id
}

resource "aws_ebs_default_kms_key" "custom_key" {
  count   = try(local.workspace.ebs_encryption_by_default.custom_key, false) ? 1 : 0
  key_arn = aws_kms_key.ebs_key[0].arn
}

resource "aws_kms_key_policy" "allow_access" {
  count = try(local.workspace.ebs_encryption_by_default.custom_key, false) ? 1 : 0

  key_id = aws_kms_key.ebs_key[0].id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
        {
          Sid      = "Allow access through EBS for all principals in the account that are authorized to use EBS"
          Effect   = "Allow"
          Principal = {
            AWS = "*"
          }
          Action   = [
            "kms:Encrypt",
            "kms:Decrypt",
            "kms:ReEncrypt*",
            "kms:GenerateDataKey*",
            "kms:CreateGrant",
            "kms:DescribeKey"
          ]
          Resource = aws_kms_key.ebs_key[0].arn
          Condition = {
            StringEquals = {
              "kms:CallerAccount" = local.workspace.aws_account_id,
              "kms:ViaService"    = "ec2.${local.workspace.aws_region}.amazonaws.com"
            }
          }
        },
        {
          Sid      = "Allow direct access to key metadata to the account"
          Effect   = "Allow"
          Principal = {
            AWS = [
              "arn:aws:iam::${local.workspace.aws_account_id}:root"
            ]
          }
          Action   = "kms:*"
          Resource = aws_kms_key.ebs_key[0].arn
      }      
    ]
  })
}
