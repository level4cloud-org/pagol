variable "account_id" {
  description = "AWS account ID."
  type        = string
}

variable "bucket_logging_enabled" {
  description = "Flag indicating whether bucket logging is enabled."
  type        = bool
}

variable "bucket_versioning_enabled" {
  description = "Flag indicating whether bucket versioning is enabled."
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

variable "event_tailer_manifest_file" {
  description = "Path to the Kubernetes manifest file for event tailer."
  type        = string
}

variable "flow_manifest_file" {
  description = "Path to the Kubernetes manifest file for flow."
  type        = string
}

variable "logging_operator_helm_file" {
  description = "Path to the Helm values file for logging operator deployment."
  type        = string
}

variable "logging_operator_manifest_file" {
  description = "Path to the Kubernetes manifest file for the logging operator."
  type        = string
}

variable "logging_operator_version" {
  description = "Version of the logging operator Helm chart to be deployed."
  type        = string
}

variable "loki_helm_file" {
  description = "Path to the Helm values file for Loki deployment."
  type        = string
}

variable "loki_storage" {
  description = "Loki storage size."
  type        = string
}

variable "loki_storage_class" {
  description = "Loki storage class name."
  type        = string
}

variable "loki_version" {
  description = "Version of the Loki Helm chart to be deployed."
  type        = string
}

variable "node_type_monitoring" {
  description = "Node type for monitoring."
  type        = string
}

variable "org_name" {
  description = "Name of the organization."
  type        = string
}

variable "output_loki_manifest_file" {
  description = "Path to the Kubernetes manifest file for Loki output."
  type        = string
}

variable "output_s3_manifest_file" {
  description = "Path to the Kubernetes manifest file for S3 output."
  type        = string
}

variable "region" {
  description = "AWS region."
  type        = string
}

variable "s3_kms_key_arn" {
  description = "ARN of the KMS key used for S3 bucket encryption."
  type        = string
}

variable "target_logging_bucket" {
  description = "Target bucket for bucket logging."
  type        = string
}

variable "tags" {
  description = "Common tags to be applied to AWS resources."
  type        = map(string)
}