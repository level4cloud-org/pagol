variable "account_id" {
  description = "AWS account ID."
  type        = string
}

variable "bucket_logging_enabled" {
  description = "Enable logging for the S3 bucket."
  type        = bool
}

variable "bucket_versioning_enabled" {
  description = "Enable versioning for the S3 bucket."
  type        = bool
}

variable "cluster_name" {
  description = "Name of the Kubernetes cluster."
  type        = string
}

variable "cluster_oidc_client_id" {
  description = "Client ID of the OIDC provider for the Kubernetes cluster."
  type        = string
}

variable "gitlab_runner_version" {
  description = "Version of the GitLab Runner Helm chart to be deployed."
  type        = string
}

variable "helm_file" {
  description = "Path to the Helm values file for GitLab Runner deployment."
  type        = string
}

variable "org_name" {
  description = "Name of the organization."
  type        = string
}

variable "region" {
  description = "AWS region where the Kubernetes cluster is deployed."
  type        = string
}

variable "runner_cache_expiration_days" {
  description = "Number of days before cached runner artifacts are cleared."
  type        = number
}

variable "runner_name" {
  description = "Name of the GitLab Runner instance."
  type        = string
}

variable "runner_tags" {
  description = "Tags associated with the GitLab Runner instance separated by comma."
  type        = string
}

variable "runner_token" {
  description = "Token used by GitLab Runner to authenticate with GitLab."
  type        = string
}

variable "s3_kms_key_arn" {
  description = "ARN of the AWS Key Management Service (KMS) key for encrypting S3 objects."
  type        = string
}

variable "tags" {
  description = "Tags to apply to the Bucket."
  type        = map(string)
}

variable "target_logging_bucket" {
  description = "Bucket where S3 bucket logs will be stored."
  type        = string
}