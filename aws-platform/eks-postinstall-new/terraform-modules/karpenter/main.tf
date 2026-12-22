resource "helm_release" "karpenter" {
  name       = "karpenter"
  namespace  = "kube-system"
  repository = "https://charts.karpenter.sh"
  chart      = "karpenter"
  version    = var.karpenter_version
  wait       = false
  values     = [templatefile(var.helm_file,
    {
      eks_name       = var.cluster_name
      eks_endpoint   = var.cluster_endpoint
      karpenter_role = aws_iam_role.karpenter.arn
    }
  )]
}

resource "kubectl_manifest" "karpenter" {
  for_each = toset(var.provisioners)
  
  yaml_body  = templatefile("${var.manifest_folder}/${each.value}.yaml",
    {
      cluster_name = var.cluster_name
    }
  )
  
  depends_on = [ helm_release.karpenter ]
}

data "aws_iam_policy_document" "karpenter" {
  version = "2012-10-17"

  statement {
    actions = [
      "ec2:CreateLaunchTemplate",
      "ec2:CreateFleet",
      "ec2:RunInstances",
      "ec2:CreateTags",
      "iam:PassRole",
      "ec2:TerminateInstances",
      "ec2:DescribeLaunchTemplates",
      "ec2:DescribeInstances",
      "ec2:DescribeSecurityGroups",
      "ec2:DescribeSubnets",
      "ec2:DescribeInstanceTypes",
      "ec2:DescribeInstanceTypeOfferings",
      "ec2:DescribeAvailabilityZones",
      "ec2:DeleteLaunchTemplate",
      "ssm:GetParameter",
      "ec2:DescribeSpotPriceHistory",
      "pricing:GetProducts"
    ]
    resources = ["*"]
    effect    = "Allow"
  }

  statement {
    effect  = "Allow"
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:DescribeKey",
      "kms:CreateGrant"
    ]
    resources = ["*"]
  }
}

data "aws_iam_policy_document" "karpenter_assume" {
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
      values   = ["system:serviceaccount:kube-system:karpenter"]
    }

    effect = "Allow"
  }
}

resource "aws_iam_policy" "karpenter" {
  name        = "${var.cluster_name}-karpenter"
  path        = "/"
  description = "Policy for karpenter"
  policy      = data.aws_iam_policy_document.karpenter.json
}

resource "aws_iam_role" "karpenter" {
  name               = "${var.cluster_name}-karpenter"
  assume_role_policy = data.aws_iam_policy_document.karpenter_assume.json
}

resource "aws_iam_role_policy_attachment" "karpenter" {
  role       = aws_iam_role.karpenter.name
  policy_arn = aws_iam_policy.karpenter.arn
}