variable "service_name" {
  type = string
}

variable "codecommit_repo" {
  type = string
}

variable "ecr_repo" {
  type = string
}

variable "deploy_worker" {
  type = string
}

variable "kms_key" {
  
}

variable "cluster_name" {
  type = string
}

variable "org_name" {
  type = string
}

variable "buildspec_file" {
  type = string
}

variable "imagedef_file" {
  type = string
}

variable "connection_arn" {
  type        = string
  default     = ""
  description = "(optional) Connection to bitbucket or github"
}

variable "connection_org_name" {
  type        = string
  default     = ""
  description = "(optional) Name of the bitbucket or github organization where repositories are"
}

data "aws_caller_identity" "current" {}

locals {
  codebuild_iam_role_name = "InfraDeployCodebuild"
}
