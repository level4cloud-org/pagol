variable "name" {
  type        = string
  description = "Cluster name"
}

variable "es_version" {
  type        = string
  description = "ElasticSearch version"
}

variable "dedicated_master_count" {
  type        = string
  description = " (Optional) Instance type of the dedicated main nodes in the cluster."
}

variable "dedicated_master_enabled" {
  type        = bool
  description = " (Optional) Whether dedicated main nodes are enabled for the cluster."
  default     = false
}

variable "dedicated_master_type" {
  type        = string
  description = "(Optional) Instance type of the dedicated main nodes in the cluster."
}



variable "instance_type" {
  type        = string
  description = "ElasticSearch instance type"
}

variable "instance_count" {
  type        = number
  default     = 1
  description = "Number of instances. When using two AZs, this value must be an even number"
}

variable "zone_awareness_enabled" {
  type    = string
  default = false
}

variable "dynamic_zone_awareness_config" {
  type        = any
  default     = []
  description = "Dynamic zone_awareness_config block"
}

variable "auto_tune_config" {
  type        = any
  default     = []
  description = "Autotune_config block"
}
variable "log_publishing_options" {
  type        = any
  default     = []
  description = "Log group options"
}

variable "az_count" {
  type        = number
  default     = 2
  description = "Number of AZs. Must be equal to availability_zone_count, inside zone_awareness_config"
}

variable "ebs_enabled" {
  type    = bool
  default = true
}

variable "ebs_iops" {
  type        = string
  default     = ""
  description = "EBS Iops"
}

variable "volume_size" {
  type    = string
  default = 15
}

variable "encrypt" {
  type        = bool
  default     = false
  description = "Flag to whether encrypt or not ES"
}

variable "vpc_id" {
  type        = string
  description = "Account VPC id"
}

variable "subnet_ids" {
  description = "Subnet ids to deploy the cluster"
}

variable "allow_security_group_ids" {
  type        = list(string)
  default     = []
  description = "List of Security Group IDs to allow connection from"
}

variable "allow_cidrs" {
  type        = list(string)
  default     = []
  description = "List of CIDRs to allow connection from"
}


variable "auto_tune_enabled" {
  type        = bool
  default     = true
  description = ""
}

variable "auto_tune_start_at" {
  type        = string
  default     = ""
  description = ""
}

variable "auto_tune_duration_days" {
  type        = string
  default     = ""
  description = ""
}

variable "auto_tune_cron" {
  type        = string
  default     = ""
  description = ""
}

variable "cloudwatch_logs_enabled" {
  type        = bool
  default     = true
  description = ""
}

variable "public_access" {
  type    = bool
  default = false
}

variable "username" {
  type = string
}

variable "kms" {
    type = string

}

variable "volume_type" {
    type = string

}

variable "override_main_response_version" {
  
}