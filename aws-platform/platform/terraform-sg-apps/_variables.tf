variable "name" {
  description = "Name of your ECS service"
}

variable "vpc_id" {
  description = "VPC id"
}

variable "port" {
  description = "Port allowed in security group"
  default     = 0
}

variable "protocol" {
  description = "Protocol allowed in security group"
  default     = "-1"
}

variable "allow_security_group_ids" {
  description = "Security group ids to allow traffic to ecs nodes"
}

variable "security_group_ecs_nodes_outbound_cidrs" {
  default = []
}

variable "environment_name" {
}

variable "alb_type" {
  description = "INTERNAL, EXTERNAL or RESTRICT"
}

variable "cluster_name" {
  
}