resource "helm_release" "autoscale" {
  name       = "cluster-autoscaler"
  namespace  = "kube-system"
  repository = "https://kubernetes.github.io/autoscaler"
  chart      = "cluster-autoscaler"
  version    = var.autoscale_version
  wait       = false
  values     = [templatefile(var.helm_file,
    {
      eks_name       = var.cluster_name
      aws_region     = var.region
      autoscale_role = aws_iam_role.autoscale.arn
    }
  )]
}

data "aws_iam_policy_document" "autoscale" {
  version = "2012-10-17"

  statement {
    actions = [
      "autoscaling:DescribeAutoScalingGroups",
      "autoscaling:DescribeAutoScalingInstances",
      "autoscaling:DescribeInstances",
      "autoscaling:DescribeLaunchConfigurations",
      "autoscaling:DescribeTags",
      "autoscaling:SetDesiredCapacity",
      "autoscaling:TerminateInstanceInAutoScalingGroup",
      "ec2:DescribeLaunchTemplateVersions",
      "ec2:DescribeInstanceTypes"
    ]

    resources = ["*"]

    effect = "Allow"
  }
}

resource "aws_iam_policy" "autoscale" {
  name        = "${var.cluster_name}-autoscale"
  path        = "/"
  description = "Policy for autoscale"
  policy      = data.aws_iam_policy_document.autoscale.json
}

data "aws_iam_policy_document" "autoscale_assume" {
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
      values   = ["system:serviceaccount:kube-system:cluster-autoscaler"]
    }

    effect = "Allow"
  }
}

resource "aws_iam_role" "autoscale" {
  name               = "${var.cluster_name}-autoscale"
  assume_role_policy = data.aws_iam_policy_document.autoscale_assume.json
}

resource "aws_iam_role_policy_attachment" "autoscale" {
  role       = aws_iam_role.autoscale.name
  policy_arn = aws_iam_policy.autoscale.arn
}