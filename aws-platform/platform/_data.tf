data "aws_organizations_organization" "org" {}

locals {
  stacks = ["platform"]
}

data "terraform_remote_state" "stack" {
  for_each = toset(local.stacks)

  backend = "s3"

  config = {
    key    = each.value != "audit" ? "env:/${terraform.workspace}/${each.value}" : "env:/${each.value}/${each.value}"
    bucket = "${local.configuration.organization_name}-terraform-backend"
    region = "${local.configuration.aws_region}"
    role_arn = "arn:aws:iam::${local.configuration.shared_account_id}:role/InfraDeployAccess" # shared-services role
  }
}
