
data "aws_ami" "eks_spot" {
  count  = var.karpenter.enabled ? 1 : 0
  owners = ["amazon"]

  filter {
    name   = "name"
    values = [var.karpenter.ami_node.ami]
  }

  filter {
    name   = "architecture"
    values = [var.karpenter.ami_node.architecture]
  }

  most_recent = true
}

data "aws_ami" "eks_spot_x86" {
  count  = var.karpenter.enabled ? 1 : 0
  owners = ["amazon"]

  filter {
    name   = "name"
    values = ["amazon-eks-node-${var.eks_version}-v*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  most_recent = true
}
