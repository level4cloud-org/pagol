variable "hosted_zone" {
  description = "Hosted zone name of records to create on Route53."
  type        = string
  default     = ""
}

variable "private_zone" {
  description = "VPC id where the load balancer and other resources will be deployed."
}

variable "name" {
  description = "Name of records to create on Route53."
  type        = string
  default     = ""
}

variable "type" {
  description = "Type of record and other resources will be deployed."
  type        = string
  default     = ""
}

variable "ttl" {
  description = "Value to TTL on records."
  type        = string
  default     = 300
}

variable "records" {
  description = "Value to create on Route53."
  type        = any
  default     = []
}
