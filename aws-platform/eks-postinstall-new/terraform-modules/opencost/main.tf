resource "helm_release" "opencost" {
  name             = "opencost"
  namespace        = "monitoring"
  repository       = "https://opencost.github.io/opencost-helm-chart"
  chart            = "opencost"
  version          = var.opencost_version
  wait             = false
  create_namespace = true
  values           = [templatefile(var.helm_file,
    {
      opencost_role = aws_iam_role.opencost.arn
    }
  )]
}

resource "aws_s3_bucket" "opencost" {
  bucket = "${var.org_name}-oc-${var.cluster_name}-${var.region}"
  tags   = var.tags
}

resource "aws_s3_bucket_versioning" "opencost" {
  count = var.bucket_versioning_enabled ? 1 : 0

  bucket = aws_s3_bucket.opencost.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "opencost" {
  bucket = aws_s3_bucket.opencost.id

  rule {
    bucket_key_enabled  = false
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.s3_kms_key_arn
    }
  }
}

resource "aws_s3_bucket_logging" "opencost" {
  count = var.bucket_logging_enabled ? 1 : 0
  
  bucket        = aws_s3_bucket.opencost.id
  target_bucket = var.target_logging_bucket
  target_prefix = "opencost"
}

data "aws_iam_policy_document" "opencost" {
  version = "2012-10-17"

  statement {
    actions = [
      "s3:ListBucket",
      "s3:GetBucketLocation"
    ]
    resources = [
      aws_s3_bucket.opencost.arn
    ]
    effect   = "Allow"
  }

  statement {
    actions = [
      "s3:PutObject",
      "s3:PutObjectAcl",
      "s3:GetObject",
      "s3:PutObjectAcl",
      "s3:DeleteObject"
    ]
    resources = [
      "${aws_s3_bucket.opencost.arn}/*"
    ]
    effect = "Allow"
  }

  statement {
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:DescribeKey"
    ]
    resources = [
      var.s3_kms_key_arn
    ]
    effect = "Allow"
  }
}

resource "aws_iam_policy" "opencost" {
  name        = "${var.cluster_name}-opencost"
  path        = "/"
  description = "Policy for opencost service"
  policy      = data.aws_iam_policy_document.opencost.json
}

data "aws_iam_policy_document" "opencost_assume" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type = "Federated"
      identifiers = [
        "arn:aws:iam::${var.account_id}:oidc-provider/${var.cluster_oidc_client_id}"
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.cluster_oidc_client_id}:sub"
      values   = ["system:serviceaccount:monitoring:opencost"]
    }

    effect = "Allow"
  }
}

resource "aws_iam_role" "opencost" {
  name               = "${var.cluster_name}-opencost"
  assume_role_policy = data.aws_iam_policy_document.opencost_assume.json
}

resource "aws_iam_role_policy_attachment" "opencost" {
  role       = aws_iam_role.opencost.name
  policy_arn = aws_iam_policy.opencost.arn
}