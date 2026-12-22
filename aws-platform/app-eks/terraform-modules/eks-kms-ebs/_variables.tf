variable "account_id" {
  description = "AWS Account ID."
  type        = string
}

variable "cluster_iam_role_arn" {
  description = "EKS Cluster role ARN."
  type        = string
}