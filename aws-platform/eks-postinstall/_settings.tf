variable "aws_role" {
  default = "InfraDeployAccess"
}

variable "WORKSPACE_FILE" {

}

provider "aws" {
  region = local.workspace.aws_region

  assume_role {
    role_arn = "arn:aws:iam::${local.workspace.aws_account_id}:role/InfraDeployAccess"
  }
}

locals {
  env       = yamldecode(file("./one-${var.WORKSPACE_FILE}.yaml"))
  workspace = local.env["workspaces"][terraform.workspace]
}