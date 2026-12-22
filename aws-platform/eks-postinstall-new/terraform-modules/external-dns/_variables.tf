variable "account_id" {
  description = "AWS account ID."
  type        = string
}

variable "cluster_name" {
  description = "Name of the Kubernetes cluster."
  type        = string
}

variable "cluster_oidc_client_id" {
  description = "Client ID of the OIDC provider for the Kubernetes cluster."
  type        = string
}

variable "domain_filters" {
  description = "List of domain filters for External DNS."
  type        = list(string)
}

variable "external_dns_version" {
  description = "Version of the External DNS Helm chart to be deployed."
  type        = string
}

variable "helm_file" {
  description = "Path to the Helm values file for External DNS Chart."
  type        = string
}

variable "region" {
  description = "AWS region where resources will be deployed."
  type        = string
}