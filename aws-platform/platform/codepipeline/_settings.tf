variable "repositories" {
  type = list(any)
}

variable "org_name" {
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

variable "kms_key" {
}

variable "bucket_policy" {
  
}

variable "bucket_public_access_block" {
  
}

data "aws_caller_identity" "current" {}

locals {
  codebuild_iam_role_name = "InfraDeployCodebuild"
}
