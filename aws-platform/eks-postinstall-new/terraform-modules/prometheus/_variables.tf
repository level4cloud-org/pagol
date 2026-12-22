variable "account_id" {
  type        = string
  description = "AWS account ID."
}

variable "bucket_logging_enabled" {
  type        = bool
  description = "Flag indicating whether bucket logging is enabled."
}

variable "bucket_versioning_enabled" {
  type        = bool
  description = "Flag indicating whether bucket versioning is enabled."
}

variable "cluster_name" {
  type        = string
  description = "Name of the cluster."
}

variable "cluster_oidc_client_id" {
  type        = string
  description = "OIDC client ID for the cluster."
}

variable "domain" {
  description = "Root domain for Grafana deployment."
  type        = string
}

variable "elb_controller_enabled" {
  type        = bool
  description = "Flag indicating whether ELB controller is enabled."
}

variable "grafana" {
  type        = any
  description = "Configuration settings for Grafana."
}

variable "grafana_manifest_file" {
  type        = string
  description = "File path for Grafana manifest."
}

variable "mimir_enabled" {
  type        = bool
  description = "Flag indicating whether Mimir is enabled."
}

variable "mimir_version" {
  type        = string
  description = "Version of Mimir."
}

variable "mimir_helm_file" {
  type        = string
  description = "File path for Mimir Helm values."
}

variable "node_type_monitoring" {
  type        = string
  description = "Node type for monitoring."
}

variable "org_name" {
  type        = string
  description = "Organization name."
}

variable "prometheus_helm_file" {
  type        = string
  description = "File path for Prometheus Helm values."
}

variable "prometheus_limits" {
  type = object({
    cpu    = string
    memory = string
  })
  description = "Resource limits for Prometheus."
}

variable "prometheus_requests" {
  type = object({
    cpu    = string
    memory = string
  })
  description = "Resource requests for Prometheus."
}

variable "prometheus_retention" {
  type        = string
  description = "Retention period for Prometheus."
}

variable "prometheus_retention_size" {
  type        = string
  description = "Retention size for Prometheus."
}

variable "prometheus_storage" {
  type        = string
  description = "Storage size for Prometheus."
}

variable "prometheus_version" {
  type        = string
  description = "Version of Prometheus."
}

variable "region" {
  type        = string
  description = "AWS region."
}

variable "s3_kms_key_arn" {
  type        = string
  description = "ARN of the KMS key for S3."
}

variable "storage_class" {
  type        = string
  description = "Storage class name for resources."
}

variable "tags" {
  type        = map(string)
  description = "Tags for AWS resources."
}

variable "target_logging_bucket" {
  type        = string
  description = "Target bucket to store logs."
}