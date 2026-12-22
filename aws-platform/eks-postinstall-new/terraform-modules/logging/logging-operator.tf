resource "helm_release" "logging_operator" {
  name             = "logging-operator"
  namespace        = "monitoring"
  repository       = "https://kube-logging.dev/helm-charts"
  chart            = "logging-operator"
  version          = var.logging_operator_version
  wait             = false
  create_namespace = true
  values           = [templatefile(var.logging_operator_helm_file,
    {
      node_type_monitoring = var.node_type_monitoring
    }
  )]
}

resource "kubectl_manifest" "logging" {
  yaml_body  = templatefile(var.logging_operator_manifest_file, {})
  
  depends_on = [ helm_release.logging_operator ]
}

resource "kubectl_manifest" "event" {
  yaml_body  = templatefile(var.event_tailer_manifest_file, {})
  
  depends_on = [ helm_release.logging_operator ]
}

resource "kubectl_manifest" "ks_flow" {
  yaml_body  = templatefile(var.flow_manifest_file, 
    {
      name        = "kube-system-flow"
      namespace   = "kube-system"
      output_loki = "kube-system-output-loki"
      output_s3   = "kube-system-output-s3"
    }
  )  
  
  depends_on = [ helm_release.logging_operator, kubectl_manifest.ks_output_loki, kubectl_manifest.ks_output_s3 ]
}

resource "aws_s3_bucket" "logging_operator" {
  bucket = "${var.org_name}-logs-loki-${var.cluster_name}-${var.region}"
  tags   = var.tags
}

resource "aws_s3_bucket_versioning" "logging_operator" {
  count = var.bucket_versioning_enabled ? 1 : 0

  bucket = aws_s3_bucket.logging_operator.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "logging_operator" {
  bucket = aws_s3_bucket.logging_operator.id

  rule {
    bucket_key_enabled  = false
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.s3_kms_key_arn
    }
  }
}

resource "aws_s3_bucket_logging" "logging_operator" {
  count = var.bucket_logging_enabled ? 1 : 0

  bucket        = aws_s3_bucket.logging_operator.id
  target_bucket = var.target_logging_bucket
  target_prefix = "logging"
}

data "aws_iam_policy_document" "logging_operator" {
  version = "2012-10-17"

  statement {
    actions = [
      "s3:ListBucket",
      "s3:GetBucketLocation"
    ]
    resources = [
      aws_s3_bucket.logging_operator.arn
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
      "${aws_s3_bucket.logging_operator.arn}/*"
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

resource "aws_iam_policy" "logging_operator" {
  name        = "${var.cluster_name}-s3-logging-banzai"
  path        = "/"
  description = "Policy for logging banzai"
  policy      = data.aws_iam_policy_document.logging_operator.json
}

data "aws_iam_policy_document" "logging_operator_assume" {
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
      values   = [
        "system:serviceaccount:monitoring:default-logging-simple-fluentbit",
        "system:serviceaccount:monitoring:default-logging-simple-fluentd"
      ]
    }

    effect = "Allow"
  }
}

resource "aws_iam_role" "logging_operator" {
  name               = "${var.cluster_name}-s3-logging-banzai"
  assume_role_policy = data.aws_iam_policy_document.logging_operator_assume.json
}

resource "aws_iam_role_policy_attachment" "logging_operator" {
  role       = aws_iam_role.logging_operator.name
  policy_arn = aws_iam_policy.logging_operator.arn
}