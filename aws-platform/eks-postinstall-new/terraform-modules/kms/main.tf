resource "aws_kms_key" "k8s_s3" {
  count = var.create_kms_for_s3 ? 1 : 0

  description         = "KMS for Kubernetes apps S3 Buckets"
  enable_key_rotation = true
}

resource "aws_kms_alias" "k8s_s3" {
  count = var.create_kms_for_s3 ? 1 : 0

  target_key_id = aws_kms_key.k8s_s3[0].id
  name          = "alias/k8s-apps-s3-${var.cluster_name}"
}

resource "aws_kms_key" "k8s_storage" {
  description         = "KMS for Kubernetes Storage"
  enable_key_rotation = true
}

resource "aws_kms_alias" "k8s_storage" {
  target_key_id = aws_kms_key.k8s_storage.id
  name          = "alias/k8s-storage-${var.cluster_name}"
}

resource "aws_iam_role_policy" "kms_policy" {
  name = "k8s-storage-kms-access"
  role = var.eks_workers_role
  
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [
      {
        Action   = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:DescribeKey"
        ]
        Effect   = "Allow"
        Resource = [aws_kms_key.k8s_storage.arn]
      }
    ]
  })
}