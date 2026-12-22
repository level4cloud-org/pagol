variable "name" {
  description = "Api Gateway name."
  type        = string
}

variable "api_type" {
  description = "Type of the API. Valid values are http or rest."
  type        = string
}

# variable "api_description" {
#   description = "Description for the API."
#   type        = string
#   default     = ""
# }

# variable "allowed_ips" {
#   description = "List of allowed IP's to access the API."
#   type        = list(any)
#   default     = []
# }

variable "api_id" { # Pull Request
  description = "ID of APIs already created."
  type        = string
  default     = null
}

variable "stage" { # Pull Request
  description = "Name of the stage already created."
  type        = string
  default     = null
}

# variable "create_api_key" {
#   description = "Boolean variable that's evaluate the creation of an api key."
#   type        = bool
#   default     = false
# }

variable "create_dns_record" {
  description = "When enabled, creates the route53 record for the custom domain."
  type        = bool
  default     = true
}

# variable "create_vpc_link" {
#   description = "Whether to create VPC Link."
#   type        = bool
#   default     = false
# }

# variable "custom_authorizers" {
#   description = "Custom authorizer variables."
#   default     = []
#   type = list(object({
#     name                          = string
#     custom_authorizer_lambda_code = string
#   }))
# }

variable "default_certificate_arn" {
  description = "Default certificate ARN to be used."
  type        = string
}

# variable "disable_execute_api_endpoint" {
#   description = "Whether to disable default API Endpoint."
#   type        = bool
# }

variable "domains" {
  description = "Domains to be created for the API GATEWAY. If `use_default_certificate` is false, `certificate_arn` must be specified."
  default     = []
  type        = list(object({
    name                    = string
    api_route_mapping       = optional(string) # Pull Request
    use_default_certificate = bool
    certificate_arn         = optional(string) # Pull Request
  }))
}

# variable "endpoint_type" {
#   description = "API Endpoint Type. Only for REST APIs. Valid values are EDGE, REGIONAL or PRIVATE."
#   type        = string
# }

# variable "environment_name" {
#   description = "Name of the environment."
#   default     = ""
#   type        = string
# }

# variable "open_api_file" {
#   description = "OpenAPI specification."
#   default     = ""
# }

# variable "private_subnet_ids" {
#   description = "List of private subnet IDs."
#   type        = list(string) 
# }

# variable "routes" {
#   description = "Routes to be created in the API."
#   default     = []
#   type = list(object({
#     name             = string
#     method           = string
#     integration_type = string
#     integration_uri  = string
#     route_mapping    = string
#     path_parameters  = list(string)
#     connection_type  = string
#   }))
# }

# variable "tags" {
#   description = "Tags to attach to VPC Link."
#   type        = map(string)
#   default     = {}
# }

# variable "target_arn" {
#   description = "Target ARN's to the VPC link."
#   default     = ""
#   type        = string
# }

# variable "vpc_id" {
#   description = "VPC ID."
#   type        = string
# }

# variable "vpc_link_target_id" {
#   description = "ARN of the resource to attach for the VPC link load balancer target."
#   type        = string
#   default     = ""
# }

# variable "vpc_link_target_port" {
#   description = "TCP Port of the resource to attach for the VPC link load balancer target."
#   type        = number
#   default     = 443
# }

variable "create_domain" {
  default     = true
}
