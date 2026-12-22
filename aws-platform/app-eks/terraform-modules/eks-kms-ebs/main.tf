resource "aws_kms_key" "eks_ebs" {
  description         = "KMS key for EKS EBS Storage"
  enable_key_rotation = true
  policy              = data.aws_iam_policy_document.ebs_decryption.json
}

resource "aws_kms_alias" "eks_ebs" {
  target_key_id = aws_kms_key.eks_ebs.id
  name          = "alias/eks-ebs"
}

data "aws_iam_policy_document" "ebs_decryption" {
  # Default KMS policy
  statement {
    sid    = "Enable IAM User Permissions"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${var.account_id}:root"]
    }

    actions = [
      "kms:*"
    ]

    resources = ["*"]
  }

  # Required for EKS
  statement {
    sid    = "Allow service-linked role use of the CMK"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = [
        var.cluster_iam_role_arn, # required for the cluster / persistentvolume-controller to create encrypted PVCs
        "arn:aws:iam::${var.account_id}:role/aws-service-role/autoscaling.amazonaws.com/AWSServiceRoleForAutoScaling", # required for the ASG to manage encrypted volumes for nodes
      ]
    }

    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:DescribeKey"
    ]

    resources = ["*"]
  }

  statement {
    sid    = "Allow attachment of persistent resources"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = [
        var.cluster_iam_role_arn,                                                                                                 
        "arn:aws:iam::${var.account_id}:role/aws-service-role/autoscaling.amazonaws.com/AWSServiceRoleForAutoScaling",
      ]
    }

    actions = [
      "kms:CreateGrant"
    ]

    resources = ["*"]

    condition {
      test     = "Bool"
      variable = "kms:GrantIsForAWSResource"
      values   = ["true"]
    }
  }
}