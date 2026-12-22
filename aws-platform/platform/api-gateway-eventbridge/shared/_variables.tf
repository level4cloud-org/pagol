variable "aws_account_id" {
  type        = string
  description = "ID of the current account."
}

variable "aws_region" {
  type = string
  description = "AWS Region."
}

variable "org_id" {
  type        = string
  description = "ID of the Organization. Only for shared-services account."
}

variable "cloudwatch_logs_export" {
  type        = bool
  default     = false
  description = "Enables the record of CloudWatch logs for the EventBridge Bus. Only for shared-services account."
}

variable "cloudwatch_logs_retention" {
  type        = number
  default     = 30
  description = "Number of days for retention of CloudWatch Logs. Only for shared-services account."
}
