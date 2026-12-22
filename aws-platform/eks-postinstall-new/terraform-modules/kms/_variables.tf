variable "cluster_name" {
  description = "Name of the Kubernetes cluster."
  type        = string
}

variable "create_kms_for_s3" {
  description = "Flag indicating whether to create KMS keys for S3."
  type        = bool
}

variable "eks_workers_role" {
  description = "IAM role for EKS worker nodes."
  type        = string
}