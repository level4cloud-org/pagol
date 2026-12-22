variable "environment_name" {
  type        = string
  description = "Name of the enviroment."
}

variable "aws_region" {
  type        = string
  default     = "us-east-1"
  description = "AWS Region where SQS will be created."
}

variable "aws_account_id" {
  type        = string
  description = "ID of the current account."
}

variable "shared_account_id" {
  type = string
  description = "Shared services account ID"
}