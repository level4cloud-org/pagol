data "aws_iam_policy_document" "efs_doc" {
  statement {
    effect = "Allow"
    actions = [
      "elasticfilesystem:DescribeAccessPoints",
      "elasticfilesystem:DescribeFileSystems",
      "elasticfilesystem:DescribeMountTargets",
      "ec2:DescribeAvailabilityZones"
    ]
    resources = ["*"]
  }
  statement {
    effect = "Allow"
    actions = [
      "elasticfilesystem:CreateAccessPoint"
    ]
    resources = ["*"]
    condition {
      test     = "StringLike"
      variable = "aws:RequestTag/efs.csi.aws.com/cluster"
      values   = ["true"]
    }
  }

  statement {
    effect = "Allow"
    actions = [
      "elasticfilesystem:DeleteAccessPoint"
    ]
    resources = ["*"]
    condition {
      test     = "StringLike"
      variable = "aws:RequestTag/efs.csi.aws.com/cluster"
      values   = ["true"]
    }
  }

  statement {
    effect = "Allow"
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:DescribeKey"
    ]
    resources = [aws_kms_key.eks-efs.arn]
  }

}


resource "aws_iam_policy" "efs_policy" {
  name        = "${data.aws_eks_cluster.cluster.id}-loki-st-policy-${local.workspace.cluster_name}"
  path        = "/"
  description = "Policy for EFS "
  policy      = data.aws_iam_policy_document.efs_doc.json
}

data "aws_iam_policy_document" "efs_assume_role_doc" {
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
        "system:serviceaccount:kube-system:aws-efs-csi-driver",
      ]
    }    
    effect = "Allow"
  }
}

resource "aws_iam_role" "efs_iam_role" {
  name               = "${data.aws_eks_cluster.cluster.id}-efs-${local.workspace.cluster_name}"
  assume_role_policy = data.aws_iam_policy_document.efs_assume_role_doc.json
}

resource "aws_iam_role_policy_attachment" "efs_role_att" {
  role       = aws_iam_role.efs_iam_role.name
  policy_arn = aws_iam_policy.efs_policy.arn
}
