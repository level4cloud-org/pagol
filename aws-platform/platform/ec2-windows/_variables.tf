variable "name" {
  type        = string
  description = "Name of EC2 instance"
}

variable "instance_name" {
  type        = string
  description = "Tag Name of EC2 instance"
}

variable "environment_name" {
  type        = string
  description = "Name of the environment where the EC2 instance is going to be created"
}

variable "account_name" {
  type        = string
  description = "Name of the AWS account where the EC2 instance is going to be created"
}

variable "ssm_enabled" {
  type        = bool
  default     = false
  description = "Indicates if SSM policies are to be created or not"
}

variable "vpc_id" {
  type        = string
  description = "ID of the VPC where the EC2 instance will be launched"
}

variable "cidr_blocks" {
  type        = list(string)
  default     = []
  description = "List of subnet CIDR blocks that will have RDP access to EC2 instance"
}

variable "ingress_rules" { # Pull Request

}

variable "source_security_group_id" {
  type        = string
  default     = ""
  description = "ID of source security group that will have RDP access to EC2 instance"
}

variable "ami_id" {
  type        = string
  description = "ID of the AMI image that will be used to lauch the instance"
}

variable "instance_type" {
  type        = string
  default     = "t2.micro"
  description = "Instance type of the EC2 instance that will be launched"
}

variable "subnet_id" {
  type        = string
  description = "ID of the subnet where the EC2 instance will be launched"
}

variable "root_volume_size" {
  type        = number
  default     = 30
  description = "Size of the root block device for the EC2 instance in GB"
}

variable "kms_key" {
  type        = string
  default     = null
  description = "KMS key to encrypt EBS"
}

variable "source_dest_check" {
  type        = bool
  default     = true
  description = "Enables the source_dest_check"
}

variable "zone_id" {
  type        = string
  description = "ID of the hosted zone where the Route53 DNS record for the EC2 Instance will be created"
}

variable "hostname_create" {
  type        = bool
  default     = false
  description = "Enables the creation of a Route53 DNS record for the EC2 instance. Uses the private IP"
}

variable "hostname" {
  type        = string
  description = "Route53 DNS name record to be created for the EC2 instance"
}

variable "hostname_list_create" {
  type        = bool
  default     = false
  description = "Enables the creation of a Route53 DNS record for the EC2 instance. Uses the private IP"
}

variable "hostname_list" {
  type        = list(string)
  description = "Route53 DNS name record to be created for the EC2 instance"
}

variable "disable_api_termination" {
  type        = bool
  default     = false
  description = "Enables termination of the EC2 instance via API"
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Extra tags to attach to resources"
}

variable "ingress_ports_tcp" {
  type        = list(number)
  description = "List of TCP ingress ports for the EC2 instance"
}

variable "ingress_ports_udp" {
  type        = list(number)
  description = "List of UDP ingress ports for the EC2 instance"
}

variable "ingress_ports_tcp_range" {
  type        = list(any)
  description = "List of TCP ingress port ranges for the EC2 instance"
}

variable "operation_system" {
  type        = string
  description = "Specify if operation system is amazon linux (amazon), red hat (rhel) or windows"
}

variable "userdata" {
  default     = ""
  description = "Extra commands to pass to userdata."
}

variable "custom_roles" {

}

variable "volume_delete_on_termination" {

}
