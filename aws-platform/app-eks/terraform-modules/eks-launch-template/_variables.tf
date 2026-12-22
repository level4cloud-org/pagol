variable "cluster_certificate_authority" {
  description = "The base64-encoded certificate data required to communicate with the cluster."
  type        = string
}

variable "cluster_endpoint" {
  description = "The endpoint for the EKS cluster's Kubernetes API server."
  type        = string
}

variable "cluster_name" {
  description = "The name of the EKS cluster."
  type        = string
}

variable "eks_version" {
  description = "The desired version of the EKS cluster control plane."
  type        = string
}

variable "karpenter" {
  description = "Karpenter configuration block."
  type        = any
  default     = {
    enabled = false
  } 
}

variable "kms_key_id" {
  description = "The KMS key ID used for EBS encryption."
  type        = string
}

variable "node_groups" {
  description = "A list of node groups."
  type        = list(any)
}

variable "nodes_security_group_id" {
  description = "Cluster's node Security group ID."
  type        = string
}

variable "tags" {
  description = "Tags to be applied to resources."
  type        = map(string)
  default     = {}
}