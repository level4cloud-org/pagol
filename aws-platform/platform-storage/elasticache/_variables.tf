variable "name" {
  type = string
}

variable "environment" {
  type = string
}

variable "port" {
  default = 6379
}

variable "ingress_cidr_blocks" {
}

variable "ingress_security_groups" {
}


variable "cluster_id" {
  type = string
}

variable "engine" {
  type = string
}

variable "engine_version" {
  type = string
}

variable "node_type" {
  type = string
}


variable "parameter_group_name" {
  type = string
}

variable "apply_immediately" {
  type    = bool
  default = true
}

variable "subnet_group_name" {
  type = string
}


variable "vpc_id" {
  
}

variable "auto_minor_version_upgrade" {
  
}

variable "automatic_failover_enabled" {
  
}

variable "description" {
  
}


variable "at_rest_encryption_enabled" {
  
}

variable "auth_token" {
  
}

variable "multi_az_enabled" {
  
}

variable "snapshot_retention_limit" {
  
}

variable "snapshot_window" {
  
}


variable "custom_parameter_group_name" {
  
}

variable "kms_key" {
  
}

variable "transit_encryption_enabled" {
  
}

variable "preferred_cache_cluster_azs" {
  
}

variable "family" {
  
}