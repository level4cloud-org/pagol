locals {
  stacks = ["platform", "app-eks", "baseline"]
}

data "terraform_remote_state" "stack" {
  for_each = toset(local.stacks)

  backend = "s3"

  config = {
    key    = "env:/${terraform.workspace}/${each.value}"
    bucket = "${local.configuration.organization_name}-terraform-backend"
    region = "${local.configuration.aws_region}"
    role_arn = "arn:aws:iam::${local.configuration.shared_account_id}:role/InfraDeployAccess" # shared-services role
  }
}

data "aws_eks_cluster_auth" "eks" {
  name = data.terraform_remote_state.stack["app-eks"].outputs.cluster_name
}