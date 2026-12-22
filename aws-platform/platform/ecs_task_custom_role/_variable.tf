variable "app" {
  description = "Application ecs object"
}

variable "trusted_services" {
  default = "ecs-tasks.amazonaws.com"
}

variable "trusted_accounts" {
  default = ""
}

variable "account_id" {
  description = "AWS Account ID"
}

variable "environment_name" {
  description = "Environment name"
}

variable "ecs_name" {
  description = "ECS name"
}

variable "region" {
  description = "Role region"
}

