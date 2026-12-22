
locals {
  tags = merge(
    {
      "Name" = format("%s", local.workspace.runner.environment)
    },
    {
      "Environment" = format("%s", local.workspace.runner.environment)
    },
    {
      "Kubernetes" = format("%s", local.workspace.cluster_name)
    }
  )

  cache_bucket_name =  "${local.workspace.runner.cache_bucket_prefix}${data.aws_caller_identity.current.account_id}-gitlab-runner-cache"
}

resource "aws_s3_bucket" "build_cache" {
  count = local.workspace.runner.enabled ? 1 : 0

  bucket = local.cache_bucket_name
  acl    = "private"

  tags = local.tags

  force_destroy = true

  versioning {
    enabled = false
  }

  lifecycle_rule {
    id      = "clear"
    enabled = true

    prefix = "runner/"

    expiration {
      days = local.workspace.runner.cache_expiration_days
    }

    noncurrent_version_expiration {
      days = local.workspace.runner.cache_expiration_days
    }
  }

  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        sse_algorithm = "AES256"
      }
    }
  }
}

data "aws_iam_policy_document" "runner_doc" {
    statement {
      sid= "allowGitLabRunnersAccessCache"
      effect= "Allow"
      actions = [
        "s3:PutObject",
        "s3:PutObjectAcl",
        "s3:GetObject",
        "s3:GetObjectAcl"
      ]
      resources = [try("${aws_s3_bucket.build_cache[0].arn }/*","*")]
    }
  
}


resource "aws_iam_policy" "runner_cache" {
  count = local.workspace.runner.enabled ? 1 : 0

  name        = "${local.workspace.runner.name}-runner-k8s"
  path        = "/"
  description = "Policy for docker machine instance to access cache"

  policy = data.aws_iam_policy_document.runner_doc.json
}

data "aws_iam_policy_document" "runner_assume_role_doc" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [replace(data.aws_eks_cluster.cluster.identity[0].oidc[0].issuer, "https:/", "arn:aws:iam::${local.workspace.aws.account_id}:oidc-provider")]
    }
    condition {
      test     = "StringEquals"
      variable = "${replace(data.aws_eks_cluster.cluster.identity[0].oidc[0].issuer, "https://", "")}:sub"
      values = [
        "system:serviceaccount:runner:${local.workspace.runner.name}-gitlab-runner",
      ]
    } 
    effect = "Allow"
  }
}

resource "aws_iam_role" "runner_iam_role" {
  count = local.workspace.runner.enabled ? 1 : 0
  name               = "${data.aws_eks_cluster.cluster.id}-runner-${local.workspace.runner.name}"
  assume_role_policy = data.aws_iam_policy_document.runner_assume_role_doc.json
}

resource "aws_iam_role_policy_attachment" "runner_role_pol_att" {
  count = local.workspace.runner.enabled ? 1 : 0
  role       = aws_iam_role.runner_iam_role[0].name
  policy_arn = aws_iam_policy.runner_cache[0].arn
}


resource "helm_release" "runner" {
  count      = local.workspace.runner.enabled ? 1 : 0
  name             = local.workspace.runner.name
  chart            = "gitlab-runner"
  repository       = "https://charts.gitlab.io"
  namespace        = "runner"
  create_namespace = true
  version          = local.workspace.runner.version

  values = [
    templatefile("${path.module}/config/values-runner.yaml", { 
        token_gitlab = local.workspace.runner.runnerRegistrationToken
        tags_gitlab = local.workspace.runner.tags
        role_arn = aws_iam_role.runner_iam_role[0].arn
        region = local.workspace.aws_region
        bucket_name = local.cache_bucket_name
        gitlab_url = try(local.workspace.runner.gitlab_url, "https://gitlab.com")
        }
        )
  ]

  }