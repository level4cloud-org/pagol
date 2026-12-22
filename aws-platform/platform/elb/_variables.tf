variable "name" {
  type = string
}

variable "environment" {
  type = string
  description = "Environment name"
  
}

variable "type" {
  type        = string
  description = "network or application"
}

variable "internal" {
  type    = bool
  default = false
  description = "Define external ou internal load balance"
}

# variable "ports" {
#   description = "map with name, port, protocol and proxy_protocol_v2"
# }

variable "target_groups" {
  description = ""
}

variable "instances" {
  description = "list of objects defining the instances attachd to each target group"
}

variable "vpc_id" {
  type = string
}

variable "stickiness_enabled" {
  type = bool
  default = true
}

variable "stickiness_type" {
  type = string
  default = "lb_cookie"
}

variable "stickiness_duration" {
  default = 86400
}

variable "hostname_create" {
  default = false
}

variable "hostname"{
  default = ""
}

variable "zone_id" {
  type        = string
  default     = ""
  description = "ID of the hosted zone where the Route53 DNS record for the EC2 Instance will be created"
}

variable "subnets" {
  description = "A list of subnets to associate with the load balancer. e.g. ['subnet-1a2b3c4d','subnet-1a2b3c4e','subnet-1a2b3c4f']"
  type        = list(string)
  default     = null
}

variable "subnet_mapping" {
  description = "A list of subnet mapping blocks describing subnets to attach to network load balancer and create an eips"
}

variable "idle_timeout" {
  default = 400
}

# variable "ssl_policy" {
#   default = "ELBSecurityPolicy-FS-1-2-Res-2020-10"
#   description = "Security policies of listener. https://docs.aws.amazon.com/elasticloadbalancing/latest/application/create-https-listener.html#describe-ssl-policies"
# }


variable "listeners" {
}

variable "rules" {
}

variable "drop_invalid_header_fields" {
  default     = true
  type        = bool
  description = "Indicates whether HTTP headers with invalid header fields are removed by the load balancer (true) or routed to targets (false)."
}

variable "enable_deletion_protection" {
  default     = false
  description = "Enable deletion protection for ALBs"
}

variable "alb_sg_extra_rules" {
  description = "Extra SG for ALBs"
}

variable "alb_http_listener" {
  default     = true
  description = "Whether to enable HTTP listeners"
}
