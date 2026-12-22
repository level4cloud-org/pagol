variable "domain" {
  type        = string
  description = "Domain to validate."
}

variable "validate_domain" {
  type        = bool
  description = "Wheter validate domain identity or not."
  default     = true
}

variable "sns_topics" {
  type        = any
  description = "List of SNS Notification Topics"
}