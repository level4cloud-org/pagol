variable "name" {
  
}

variable "kms_key" {
  
}

variable "policy" {
  
}

variable "visibility_timeout_seconds" {
  default = 30
}

variable "sns_subscribers" {
  
}

variable "enable_lambda_trigger" {
  type = bool
  default = false
}

variable "lambda_function_name" {
  type = string
}

variable "environment" {
  
}

variable "aws_account" {
  
}

variable "aws_region" {
  
}

variable "sqs_dlq" {
  
}

variable "fifo_queue" {
  
}

variable "content_based_deduplication" {
  
}
