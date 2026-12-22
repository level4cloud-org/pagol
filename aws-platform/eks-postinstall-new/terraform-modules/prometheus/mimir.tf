resource "helm_release" "mimir" {
  count = var.mimir_enabled ? 1 : 0

  name             = "mimir-distributed"
  namespace        = "monitoring"
  repository       = "https://grafana.github.io/helm-charts"
  chart            = "mimir-distributed"
  version          = var.mimir_version
  wait             = false
  create_namespace = true
  values           = [templatefile(var.mimir_helm_file,
    {
      aws_region           = var.region
      bucket_name          = aws_s3_bucket.prometheus[0].id
      mimir_role           = aws_iam_role.mimir[0].arn
      node_type_monitoring = var.node_type_monitoring
      storage_class        = var.storage_class
    }
  )]
}

resource "aws_s3_bucket" "prometheus" {
  count = var.mimir_enabled ? 1 : 0

  bucket = "${var.org_name}-prometheus-${var.cluster_name}-${var.region}"
  tags   = var.tags
}

resource "aws_s3_bucket_versioning" "prometheus" {
  count = var.mimir_enabled && var.bucket_versioning_enabled ? 1 : 0

  bucket = aws_s3_bucket.prometheus[0].id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "prometheus" {
  count = var.mimir_enabled ? 1 : 0  

  bucket = aws_s3_bucket.prometheus[0].id

  rule {
    bucket_key_enabled  = false
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.s3_kms_key_arn
    }
  }
}

resource "aws_s3_bucket_logging" "prometheus" {
  count = var.mimir_enabled && var.bucket_logging_enabled ? 1 : 0

  bucket        = aws_s3_bucket.prometheus[0].id
  target_bucket = var.target_logging_bucket
  target_prefix = "prometheus"
}

data "aws_iam_policy_document" "mimir" {
  count = var.mimir_enabled ? 1 : 0

  version = "2012-10-17"

  statement {
    actions = [
      "s3:ListBucket",
      "s3:GetBucketLocation"
    ]
    resources = [
      aws_s3_bucket.prometheus[0].arn
    ]
    effect = "Allow"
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
      "${aws_s3_bucket.prometheus[0].arn}/*"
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

resource "aws_iam_policy" "mimir" {
  count = var.mimir_enabled ? 1 : 0 

  name        = "${var.cluster_name}-prometheus-mimir"
  path        = "/"
  description = "Policy for prometheus service"
  policy      = data.aws_iam_policy_document.mimir[0].json
}

data "aws_iam_policy_document" "mimir_assume" {
  count = var.mimir_enabled ? 1 : 0 

  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [
        "arn:aws:iam::${var.account_id}:oidc-provider/${var.cluster_oidc_client_id}"
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.cluster_oidc_client_id}:sub"
      values   = ["system:serviceaccount:monitoring:grafana-mimir"]
    }

    effect = "Allow"
  }
}

resource "aws_iam_role" "mimir" {
  count = var.mimir_enabled ? 1 : 0 

  name               = "${var.cluster_name}-prometheus-mimir"
  assume_role_policy = data.aws_iam_policy_document.mimir_assume[0].json
}

resource "aws_iam_role_policy_attachment" "mimir" {
  count = var.mimir_enabled ? 1 : 0 
  
  role       = aws_iam_role.mimir[0].name
  policy_arn = aws_iam_policy.mimir[0].arn
}