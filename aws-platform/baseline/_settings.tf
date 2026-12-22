data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

variable "aws_role" {
  default = "InfraDeployAccess"
}

locals {
  configuration = yamldecode(file("./config.${terraform.workspace}.yaml"))
}

locals {
  env       = yamldecode(file("./one.yaml"))
  workspace = local.env["workspaces"][terraform.workspace]
}

provider "aws" {
  region = local.workspace.aws_region

  assume_role {
    role_arn = "arn:aws:iam::${local.workspace.aws_account_id}:role/${var.aws_role}"
  }
}

terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "4.60.0"
    }
  }
}