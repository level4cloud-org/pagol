data "aws_eks_cluster" "cluster" {
  name = local.workspace.cluster_name
}

data "aws_eks_cluster_auth" "cluster" {
  name = local.workspace.cluster_name
}

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

data "aws_iam_role" "workers" {
  name = "eks-workers-${local.workspace.cluster_name}-${data.aws_region.current.name}"
}

data "aws_security_group" "workers" {
  filter {
    name   = "tag:Name"
    values = ["${local.workspace.cluster_name}-eks_worker_sg"]
  }
}

data "aws_vpc" "selected" {
  filter {
    name   = "tag:Name"
    values = ["${local.workspace.environment_name}-VPC"]
  }
}

data "aws_subnet_ids" "private" {
  vpc_id = data.aws_vpc.selected.id

  filter {
    name   = "tag:Scheme"
    values = ["private"]
  }

  # filter {
  #   name   = "tag:Az"
  #   values = ["A", "B", "C", "D", "F"]
  # }
}
