resource "aws_security_group" "efs" {
  name        = "efs-sg-eks-${var.cluster_name}"
  description = "Security Group for EFS kubernetes"
  vpc_id      = var.vpc_id

  ingress {
    from_port = 2049
    to_port   = 2049
    protocol  = "tcp"
    security_groups = [
      var.cluster_nodes_security_group_id
    ]
  }

  tags = {
    Name = "efs-sg-eks-${var.cluster_name}"
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_efs_file_system" "k8s" {
  encrypted                       = true
  kms_key_id                      = var.storage_key_arn
  tags                            = var.tags
  throughput_mode                 = var.throughput_mode
  provisioned_throughput_in_mibps = var.provisioned_throughput_in_mibps
}

resource "aws_efs_mount_target" "k8s" {
  count = length(var.subnet_ids)
  
  file_system_id  = aws_efs_file_system.k8s.id
  subnet_id       = element(var.subnet_ids, count.index)
  security_groups = [aws_security_group.efs.id]
}

resource "helm_release" "efs" {
  name       = "aws-efs-csi-driver"
  namespace  = "kube-system"
  repository = "https://kubernetes-sigs.github.io/aws-efs-csi-driver/"
  chart      = "aws-efs-csi-driver"
  version    = var.efs_version
  values     = [templatefile(var.helm_file,
    {
      efs_role = aws_iam_role.efs.arn
    }
  )]
}

resource "kubernetes_storage_class_v1" "efs" {
  metadata {
    name = "efs-sc"
  }
  
  storage_provisioner = "efs.csi.aws.com"
  reclaim_policy      = "Delete"
  volume_binding_mode = "Immediate"

  parameters = {
    provisioningMode = "efs-ap"
    fileSystemId     = aws_efs_file_system.k8s.id
    directoryPerms   = "700"
    gidRangeStart    = "1000"
    gidRangeEnd      = "2000"
    basePath         = "/dynamic_provisioning"  
  }
}

data "aws_iam_policy_document" "efs" {
  version = "2012-10-17"

  statement {
    actions = [
      "elasticfilesystem:DescribeAccessPoints",
      "elasticfilesystem:DescribeFileSystems",
      "elasticfilesystem:DescribeMountTargets",
      "ec2:DescribeAvailabilityZones"
    ]
    resources = ["*"]
    effect    = "Allow"
  }

  statement {
    actions = [
      "elasticfilesystem:CreateAccessPoint"
    ]
    resources = ["*"]
    effect    = "Allow"

    condition {
      test     = "StringLike"
      variable = "aws:RequestTag/efs.csi.aws.com/cluster"
      values   = ["true"]
    }
  }

  statement {
    actions = [
      "elasticfilesystem:TagResource"
    ]
    resources = ["*"]
    effect    = "Allow"

    condition {
      test     = "StringLike"
      variable = "aws:ResourceTag/efs.csi.aws.com/cluster"
      values   = ["true"]
    }
  }

  statement {
    actions = [
      "elasticfilesystem:DeleteAccessPoint"
    ]
    resources = ["*"]
    effect    = "Allow"

    condition {
      test     = "StringLike"
      variable = "aws:ResourceTag/efs.csi.aws.com/cluster"
      values   = ["true"]
    }
  }

  statement {
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:DescribeKey"
    ]
    resources = [var.storage_key_arn]
    effect    = "Allow"
  }
}

resource "aws_iam_policy" "efs" {
  name        = "${var.cluster_name}-efs"
  path        = "/"
  description = "Policy for EFS Driver Create Access Point"
  policy      = data.aws_iam_policy_document.efs.json
}

data "aws_iam_policy_document" "efs_assume" {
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
      values   = ["system:serviceaccount:kube-system:aws-efs-csi-driver"]
    }

    effect = "Allow"
  }
}

resource "aws_iam_role" "efs" {
  name               = "${var.cluster_name}-efs"
  assume_role_policy = data.aws_iam_policy_document.efs_assume.json
}

resource "aws_iam_role_policy_attachment" "efs" {
  role       = aws_iam_role.efs.name
  policy_arn = aws_iam_policy.efs.arn
}