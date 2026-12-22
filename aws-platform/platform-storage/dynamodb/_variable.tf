variable "name" {
  type = string
}

variable "billing_mode" {
    type = string
}

variable "read_capacity" {
    type = number
}

variable "write_capacity" {
  
}

variable "ttl" {
  type = bool
  default = false
}

variable "hash_key" {
    type = string
}

variable "range_key" {
    type = string
}

variable "attribute" {
  
}

variable "replica" {
  
}

variable "kms_key_arn" {
  
}

variable "environment" {
  
}

variable "point_in_time_recovery" {
  
}

variable "autoscale" {
  
}