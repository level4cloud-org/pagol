resource "helm_release" "external_dns" {
  name       = "external-dns"
  namespace  = "kube-system"
  repository = "https://charts.bitnami.com/bitnami"
  chart      = "external-dns"
  version    = var.external_dns_version
  wait       = false
  values     = [templatefile(var.helm_file,
    {
      aws_region        = var.region
      eks_name          = var.cluster_name
      domain_filters    = "${jsonencode(var.domain_filters)}"
      external_dns_role = aws_iam_role.external_dns.arn
    }
  )]
}

data "aws_iam_policy_document" "external_dns" {
  version = "2012-10-17"

  statement {
    sid       = "ChangeResourceRecordSets"
    actions   = ["route53:ChangeResourceRecordSets"]
    resources = ["*"]
    effect    = "Allow"
  }

  statement {
    sid       = "ListResourceRecordSets"
    actions   = [
      "route53:ListHostedZones",
      "route53:ListResourceRecordSets",
      "route53:ListTagsForResource"
    ]
    resources = ["*"]
    effect    = "Allow"
  }
}

resource "aws_iam_policy" "external_dns" {
  name        = "${var.cluster_name}-external-dns-policy"
  path        = "/"
  description = "Policy for external-dns service"
  policy      = data.aws_iam_policy_document.external_dns.json
}

data "aws_iam_policy_document" "external_dns_assume" {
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
      values   = ["system:serviceaccount:kube-system:external-dns"]
    }

    effect = "Allow"
  }
}

resource "aws_iam_role" "external_dns" {
  name               = "${var.cluster_name}-external-dns"
  assume_role_policy = data.aws_iam_policy_document.external_dns_assume.json
}

resource "aws_iam_role_policy_attachment" "external_dns" {
  role       = aws_iam_role.external_dns.name
  policy_arn = aws_iam_policy.external_dns.arn
}