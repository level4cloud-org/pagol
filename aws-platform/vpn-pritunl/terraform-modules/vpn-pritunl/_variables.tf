variable "name" {
  description = "VPN Name"
  type        = string
}

variable "domain_name" {
  description = "Domain name for VPN DNS record"
  type        = string
}

variable "instance_config" {
  description = "Configuration options for VPN EC2 instance"
  type = object({
    ingress_rules = list(object({
      name               = string
      from_port          = number
      to_port            = number
      protocol           = string
      cidr_blocks        = list(string)
      security_group_ids = list(string)
    }))
    cloud_init_file = object({
      enabled = bool
      name    = string
    })
    instance_type    = string
    volume_size      = number
    volume_type      = string
    create_key_pair  = bool
    managed_policies = list(string)
    monitoring       = bool
    tags             = map(string)
  })
}

variable "load_balance_config" {
  description = "VPN Load Balancer configuration"
  type        = object({
    name                             = string
    type                             = string
    enable_cross_zone_load_balancing = bool
    internet_access                  = bool
    env                              = string
    ingress_rules                    = list(any)
    targets                          = list(any)
  })
}

variable "certificate_arn" {
  description = "Certificate ARN for the domain"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs for VPN EC2 Instance"
  type        = list(string)
}

variable "public_subnet_ids" {
  description = "List of public subnet IDs for VPN ELB"
  type        = list(string)
}

variable "vpc_id" {
  description = "VPC ID for VPN"
  type        = string
}