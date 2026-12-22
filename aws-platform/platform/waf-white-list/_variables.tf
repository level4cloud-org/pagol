variable "name" {
  type = string
}

variable "description" {
  type = string
}

variable "scope" {
  type        = string
  description = "The scope of this Web ACL. Set REGIONAL for ALB. Valid options: CLOUDFRONT, REGIONAL"
}

variable "ip_version" {
  type        = string
  description = "IPV4 or IPV6 for IP Set"
}

variable "addresses" {
  type        = list
  description = "IP White list"
}

variable "waf_arn" {
  type        = string
  default     = null
  description = "The ARN of the WAF WebACL (output)"
}

variable "logs_enabled" {
  type        = bool
  default     = false
  description = "Enable CloudWatch Logging"
}

variable "retention_log_days" {
  type        = number
  default     = 7
  description = "CloudWatch Logging Retention in Days"
}
