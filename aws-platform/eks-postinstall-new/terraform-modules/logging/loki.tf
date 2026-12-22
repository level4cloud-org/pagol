resource "helm_release" "loki" {
  name             = "loki"
  namespace        = "monitoring"
  repository       = "https://grafana.github.io/helm-charts"
  chart            = "loki"
  version          = var.loki_version
  wait             = false
  create_namespace = true
  values           = [templatefile(var.loki_helm_file,
    {
      loki_role            = aws_iam_role.loki.arn
      bucket_name          = aws_s3_bucket.loki.id
      aws_region           = var.region
      node_type_monitoring = var.node_type_monitoring
      loki_storage         = var.loki_storage
      loki_storage_class   = var.loki_storage_class
    }
  )]
}

resource "kubectl_manifest" "ks_output_loki" {
  yaml_body  = templatefile(var.output_loki_manifest_file,
    {
      name      = "kube-system-output-loki"
      namespace = "kube-system"
    }
  )
  
  depends_on = [ helm_release.logging_operator ]
}

resource "kubectl_manifest" "ks_output_s3" {
  yaml_body  = templatefile(var.output_s3_manifest_file,
    {
      name      = "kube-system-output-s3"
      namespace = "kube-system"
      s3_bucket = aws_s3_bucket.logging_operator.id
      s3_region = var.region
    }
  )
  
  depends_on = [ helm_release.logging_operator ]
}

resource "aws_s3_bucket" "loki" {
  bucket = "${var.org_name}-logs-loki-st-${var.cluster_name}-${var.region}"
  tags   = var.tags
}

resource "aws_s3_bucket_versioning" "loki" {
  count = var.bucket_versioning_enabled ? 1 : 0

  bucket = aws_s3_bucket.loki.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "loki" {
  bucket = aws_s3_bucket.loki.id

  rule {
    bucket_key_enabled  = false
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.s3_kms_key_arn
    }
  }
}

resource "aws_s3_bucket_logging" "loki" {
  count = var.bucket_logging_enabled ? 1 : 0

  bucket        = aws_s3_bucket.loki.id
  target_bucket = var.target_logging_bucket
  target_prefix = "loki"
}

data "aws_iam_policy_document" "loki" {
  version = "2012-10-17"

  statement {
    actions = [
      "s3:ListBucket",
      "s3:GetBucketLocation"
    ]
    resources = [
      aws_s3_bucket.loki.arn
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
      "${aws_s3_bucket.loki.arn}/*"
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

resource "aws_iam_policy" "loki" {
  name        = "${var.cluster_name}-grafana-loki"
  path        = "/"
  description = "Policy for grafana loki service"
  policy      = data.aws_iam_policy_document.loki.json
}

data "aws_iam_policy_document" "loki_assume" {
  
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
      values   = ["system:serviceaccount:monitoring:loki"]
    }

    effect = "Allow"
  }
}

resource "aws_iam_role" "loki" {
  name               = "${var.cluster_name}-grafana-loki"
  assume_role_policy = data.aws_iam_policy_document.loki_assume.json
}

resource "aws_iam_role_policy_attachment" "loki" {
  role       = aws_iam_role.loki.name
  policy_arn = aws_iam_policy.loki.arn
}