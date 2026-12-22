variable "iam_role_name" {
  description = "Name of the IAM Role to be created."
  type        = string 
}

variable "tags" {
  description = "Tags to apply to IAM Role."
  type        = map(string)
  default     = {} 
}

variable "iam_role_additional_policies" {
  description = "List of IAM Roles ARN to attach to the IAM Role."
  type        = list(string)
  default     = []
}