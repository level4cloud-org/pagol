data "aws_caller_identity" "current" {}

variable "aws_role" {
  default = "InfraDeployAccess"
}

locals {
  configuration = yamldecode(file("./config.${terraform.workspace}.yaml"))
}

provider "aws" {
  region = local.configuration.aws_region

  assume_role {
    role_arn = "arn:aws:iam::${local.configuration.aws_account_id}:role/${var.aws_role}"
  }
}