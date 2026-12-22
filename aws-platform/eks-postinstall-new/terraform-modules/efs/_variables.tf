variable "account_id" {
  description = "AWS account ID."
  type        = string
}

variable "cluster_name" {
  description = "Name of the Kubernetes cluster."
  type        = string
}

variable "cluster_nodes_security_group_id" {
  description = "ID of the security group associated with the Kubernetes cluster nodes."
  type        = string
}

variable "cluster_oidc_client_id" {
  description = "Client ID of the OIDC provider for the Kubernetes cluster."
  type        = string
}

variable "efs_version" {
  description = "Version of the AWS EFS CSI Driver Helm chart to be deployed."
  type        = string
}

variable "throughput_mode" {
  description = "Throughput mode for the file system."
  type        = string
}

variable "provisioned_throughput_in_mibps" {
  description = "Throughput, measured in MiB/s, that can be provisioned for the file system."
  type        = number
}

variable "helm_file" {
  description = "Path to the Helm values file for the AWS EFS CSI Driver deployment."
  type        = string
}

variable "storage_key_arn" {
  description = "ARN of the AWS Key Management Service (KMS) key for encrypting EFS volumes."
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs where the EFS mount targets will be created."
  type        = list(string)
}

variable "tags" {
  description = "Tags to apply to the EFS file system."
  type        = map(string)
}

variable "vpc_id" {
  description = "ID of the Virtual Private Cloud (VPC) where the EFS security group will be created."
  type        = string
}