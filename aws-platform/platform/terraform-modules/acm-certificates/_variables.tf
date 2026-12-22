variable "domains" {
  description = "A list of domain names for which ACM certificate will be requested."
  type        = list(string)
}

variable "validation_method" {
  description = "The method used for domain validation, e.g., 'DNS' or 'EMAIL'."
  type        = string
  default     = "DNS"
}

variable "validate" {
  description = "A boolean variable indicating whether or not to perform domain validation."
  type        = bool
  default     = true 
}

variable "hosted_zone_id" {
  description = "The ID of the Route 53 hosted zone where DNS records for domain validation will be created."
  type        = string 
}