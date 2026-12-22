variable "vpc_id" {
  default = ""
  type = string
}

variable "subnet_ids" {
  default =  []
  type = list
}

variable "security_group_ids" {
  default =  []
  type = list
}



variable "codecommit_repo" {
  type = string
}



variable "deploy_app" {
  type = string
}

variable "org_name" {
  type = string
}

variable "buildspec_file" {
  type = string
}

variable "kms_key" {
  
}

variable "connection_arn" {
  type        = string
  default     = ""
  description = "(optional) Connection to bitbucket or github"
}

variable "connection_source_type" {
  type        = string
  default     = ""
  description = "(optional) Connection to bitbucket or github"
}

variable "connection_location" {
  type        = string
  default     = ""
  description = "(optional) Connection to bitbucket or github"
}

variable "branch_name"{
  type        = string
  default     = ""
  description = "(optional) Connection to bitbucket or github"
}

variable "approval"{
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
