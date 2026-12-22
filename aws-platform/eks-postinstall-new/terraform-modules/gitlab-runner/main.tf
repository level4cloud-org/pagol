resource "helm_release" "gitlab_runner" {
  name             = "gitlab-runner"
  namespace        = "runner"
  repository       = "https://charts.gitlab.io"
  chart            = "gitlab-runner"
  version          = var.gitlab_runner_version
  wait             = false
  create_namespace = true
  values           = [templatefile(var.helm_file,
    {
      runner_name  = var.runner_name
      runner_role  = aws_iam_role.runner.arn
      bucket_name  = aws_s3_bucket.gitlab_runner.id
      aws_region   = var.region
      runner_tags  = var.runner_tags
      runner_token = var.runner_token
    }
  )]
}

resource "aws_s3_bucket" "gitlab_runner" {
  bucket        = "${var.org_name}-runner-${var.cluster_name}-${var.region}"
  force_destroy = true
  tags          = var.tags
}

resource "aws_s3_bucket_versioning" "gitlab_runner" {
  count = var.bucket_versioning_enabled ? 1 : 0

  bucket = aws_s3_bucket.gitlab_runner.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "gitlab_runner" {
  bucket = aws_s3_bucket.gitlab_runner.id

  rule {
    id = "clear"
    
    status = "Enabled"
    
    filter {
      prefix = "runner/"
    }
    
    expiration {
      days = var.runner_cache_expiration_days
    }

    noncurrent_version_expiration {
      noncurrent_days = var.runner_cache_expiration_days
    }
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "gitlab_runner" {
  bucket = aws_s3_bucket.gitlab_runner.id

  rule {
    bucket_key_enabled  = false
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.s3_kms_key_arn
    }
  }
}

resource "aws_s3_bucket_logging" "gitlab_runner" {
  count = var.bucket_logging_enabled ? 1 : 0

  bucket        = aws_s3_bucket.gitlab_runner.id
  target_bucket = var.target_logging_bucket
  target_prefix = "gitlab-runner"
}

data "aws_iam_policy_document" "runner" {
  version = "2012-10-17"

  statement {
    actions = [
      "s3:ListBucket",
      "s3:GetBucketLocation"
    ]
    resources = [
      aws_s3_bucket.gitlab_runner.arn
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
      "${aws_s3_bucket.gitlab_runner.arn}/*"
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

resource "aws_iam_policy" "runner" {
  name        = "${var.cluster_name}-runner"
  path        = "/"
  description = "Policy for docker machine instance to access cache"
  policy      = data.aws_iam_policy_document.runner.json
}

data "aws_iam_policy_document" "runner_assume" {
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
      values   = ["system:serviceaccount:runner:${var.runner_name}-gitlab-runner"]
    }

    effect = "Allow"
  }
}

resource "aws_iam_role" "runner" {
  name               = "${var.cluster_name}-runner"
  assume_role_policy = data.aws_iam_policy_document.runner_assume.json
}

resource "aws_iam_role_policy_attachment" "runner" {
  role       = aws_iam_role.runner.name
  policy_arn = aws_iam_policy.runner.arn
}