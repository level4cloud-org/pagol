resource "aws_kms_key" "eks-efs" {
  enable_key_rotation = true
}

resource "aws_efs_file_system" "eks" {
  encrypted  = true
  kms_key_id = aws_kms_key.eks-efs.arn
  throughput_mode = local.workspace.efs.throughput_mode
  provisioned_throughput_in_mibps = local.workspace.efs.throughput_mode == "provisioned" ? local.workspace.efs.provisioned_throughput_in_mibps : null
}

resource "aws_security_group" "efs" {
  name   = "EFS-SG-EKS"
  vpc_id = data.aws_vpc.selected.id
}

resource "aws_security_group_rule" "efs_rule" {
  security_group_id        = aws_security_group.efs.id
  type                     = "ingress"
  from_port                = 2049
  to_port                  = 2049
  protocol                 = "tcp"
  source_security_group_id = try(local.workspace.eks_sg, data.aws_security_group.workers.id)
}

resource "aws_efs_mount_target" "target" {
  for_each        = data.aws_subnet_ids.private.ids
  file_system_id  = aws_efs_file_system.eks.id
  subnet_id       = each.value
  security_groups = [aws_security_group.efs.id]
}


resource "helm_release" "efs" {
  depends_on = [
    aws_efs_mount_target.target
  ]
  count            = local.workspace.efs.enabled ? 1 : 0
  name             = "aws-efs-csi-driver"
  chart            = "aws-efs-csi-driver"
  repository       = "https://kubernetes-sigs.github.io/aws-efs-csi-driver/"
  namespace        = "kube-system"
  create_namespace = true
  version          = try(local.workspace.efs.version, "2.3.2")

  set {
    name  = "controller.serviceAccount.create"
    value = true
  }

  set {
    name  = "controller.serviceAccount.name"
    value = "aws-efs-csi-driver"
  }

  set {
    name  = "controller.serviceAccount.annotations.eks\\.amazonaws\\.com/role-arn"
    value = aws_iam_role.efs_iam_role.arn
  }

  set {
    name  = "node.serviceAccount.create"
    value = false
  }


  set {
    name  = "node.serviceAccount.name"
    value = "aws-efs-csi-driver"
  }


}

  resource "kubectl_manifest" "efs" {
  count      = local.workspace.efs.enabled ? 1 : 0
  depends_on = [helm_release.efs]
  yaml_body  = templatefile("${path.module}/manifests/efs-sc.yaml", 
   {
    fileSystemId = aws_efs_file_system.eks.id
   })
}
