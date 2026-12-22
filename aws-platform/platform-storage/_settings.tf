variable "aws_role" {
  default = "InfraDeployAccess"
}

variable "WORKSPACE_FILE" {
}

provider "aws" {
  region = local.workspace.aws_region

  assume_role {
    role_arn = "arn:aws:iam::${local.workspace.aws_account_id}:role/${var.aws_role}"
  }
}

provider "aws" {
  region = "us-east-1"
  alias  = "us-east-1"

  assume_role {
    role_arn = "arn:aws:iam::${local.workspace.aws_account_id}:role/${var.aws_role}"
  }
}

provider "aws" {
  alias  = "us-east-2"
  region = "us-east-2"
}

locals {
  env       = yamldecode(file("./one-${var.WORKSPACE_FILE}.yaml"))
  workspace = local.env["workspaces"][terraform.workspace]

}

data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">=4.28.0"
    }
  }
}
