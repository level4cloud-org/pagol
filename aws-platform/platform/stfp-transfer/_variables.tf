variable "name" {
  type        = string
  description = "Name of SFTP"
}

variable "identity_provider_type"{
    description = "Identity Provider Type"
}

variable "protocols"{
    description = "the file transfer protocol or protocols over which your file transfer protocol client can connect to your server's endpoint. This defaults to SFTP"
}

variable "domain" {
    description = "The domain of the storage system that is used for file transfers. Valid values are: S3 and EFS"
}

variable "endpoint_type"{
    description = "If you connect to a VPC (or VPC_ENDPOINT), your SFTP server isn't accessible over the public internet. If you want to connect your SFTP server via public internet, set PUBLIC"
}

variable "hostname_create" {
  type        = bool
  default     = false
  description = "Enables the creation of a Route53 DNS record for the EC2 instance. Uses the private IP"
}

variable "zone_id" {
  type        = string
  description = "ID of the hosted zone where the Route53 DNS record for the EC2 Instance will be created"
}

variable "hostname" {
  type        = string
  description = "Route53 DNS name record to be created for the EC2 instance"
}

variable "force_destroy"{
    description = "all users should be deleted so that the Server can be destroyed without error."
} 

variable "security_policy_name"{
    description = "Security Policy Name"
}

variable "endpoint_details"{
    description = "The virtual private cloud (VPC) endpoint settings that you want to configure for your SFTP server."
}

variable "logging_enabled"{
    type = bool
    default = true
}

variable "users" {
    type = any
    default = {}
}

variable "public_subnet_ids" {
  description = "List of public subnet IDs where the SFTP will be created."
  type        = list(string)
}

variable "vpc_id" {
  description = "ID of the Virtual Private Cloud (VPC) where the SFTP will be created."
  type        = string
}