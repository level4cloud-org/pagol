variable "account_id" {
  description = "AWS account ID."
  type        = string
}

variable "bucket_logging_enabled" {
  description = "Whether to enable logging for the OpenCost S3 bucket."
  type        = bool
}

variable "bucket_versioning_enabled" {
  description = "Whether to enable versioning for the OpenCost S3 bucket."
  type        = bool
}

variable "cluster_name" {
  description = "Name of the cluster."
  type        = string
}

variable "cluster_oidc_client_id" {
  description = "OIDC client ID for the Kubernetes cluster."
  type        = string
}

variable "helm_file" {
  description = "Path to the Helm values file for OpenCost."
  type        = string
}

variable "org_name" {
  description = "Name of the organization."
  type        = string
}

variable "opencost_version" {
  description = "Version of the OpenCost Helm chart to be deployed."
  type        = string
}

variable "region" {
  description = "AWS region where the resources will be provisioned."
  type        = string
}

variable "s3_kms_key_arn" {
  description = "ARN of the AWS KMS key used for server-side encryption of the OpenCost S3 bucket."
  type        = string
}

variable "tags" {
  description = "A map of tags to assign to the OpenCost S3 bucket."
  type        = map(string)
}

variable "target_logging_bucket" {
  description = "The target bucket where to store logs."
  type        = string
}