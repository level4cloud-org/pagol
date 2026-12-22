locals {
  default_policy = [{
    Sid    = "Enable IAM User Permissions"
    Effect = "Allow"
    Action = ["kms:*"]
    Resource = "*"
    Principal = {
      AWS = "arn:aws:iam::${var.account_id}:root"
    }
  },
  {
    Effect = "Allow"
    Action = [
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:Encrypt",
      "kms:DescribeKey",
      "kms:Decrypt",
      "kms:CreateGrant"
    ]
    Resource = "*"
    Principal = {
      AWS = "arn:aws:iam::${var.account_id}:role/aws-service-role/autoscaling.amazonaws.com/AWSServiceRoleForAutoScaling"
    }
  }]
}

resource "aws_kms_key" "this" {
  description         = "KMS Key for EBS"
  enable_key_rotation = true
  policy              = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": ${jsonencode(local.default_policy)}
}
POLICY
}

resource "aws_kms_alias" "this" {
  target_key_id = aws_kms_key.this.id
  name          = "alias/ebs"
}