variable "webhook_teams" {
  description = "The webhook URL for Microsoft Teams"
  type        = string
}

variable "webhook_google" {
  description = "The webhook URL for Google"
  type        = string
}

variable "slack_channel" {
  description = "The Slack channel to send notifications to"
  type        = string
}

variable "slack_token" {
  description = "The Slack token for authentication"
  type        = string
  sensitive   = true
}

variable "endpoint_type" {
  description = "The type of endpoint for notifications"
  type        = string
}

variable "lambda_function_name" {
  type = string
  default = "notification-securityhub"
  description = "Lambda to send the securityhub notifications to slack"
}
