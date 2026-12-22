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

  default_tags {
    tags = {
      "Created by" = "Terraform"
    }
  }
}

provider "aws" {
  region = "us-east-1"
  alias  = "us-east-1"

  assume_role {
    role_arn = "arn:aws:iam::${local.workspace.aws_account_id}:role/${var.aws_role}"
  }
}

locals {
  env       = yamldecode(file("./one-${var.WORKSPACE_FILE}.yaml"))
  workspace = local.env["workspaces"][terraform.workspace]
  repositories = [
    {
      name       = "audit"
      workspaces = ["us-east-1"]
    },
    {
      name = "baseline"
      workspaces = [
        "audit-us-east-1-default",
        "shared-services-us-east-1-default",
        "bankeiro-nonprod-us-east-1-default",
        "bankeiro-prod-us-east-1-default",
        "matera-nonprod-us-east-1-default",
        "matera-prod-us-east-1-default",
        "funcao-nonprod-us-east-1-default",
        "funcao-prod-us-east-1-default"
      ]
    },
    {
      name = "identity"
      workspaces = [
        "shared-services",
        "bankeiro-nonprod",
        "bankeiro-prod",
        "matera-nonprod",
        "matera-prod",
        "funcao-nonprod",
        "funcao-prod"
      ]
    },
    {
      name = "platform"
      workspaces = [
        "shared-services-us-east-1-default",
        "bankeiro-nonprod-us-east-1-hml"
      ]
    },
    {
      name       = "inicial"
      workspaces = ["default"]
    },
    {
      name       = "platform-storage"
      workspaces = ["default"]
    },
    {
      name       = "serverless"
      workspaces = ["default"]
    }      
  ]
}

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.34.0"
    }
  }
}
