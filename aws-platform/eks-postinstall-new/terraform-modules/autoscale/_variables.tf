variable "account_id" {
  description = "AWS account ID."
  type        = string
}

variable "autoscale_version" {
  description = "Version of the cluster autoscaler chart to be deployed."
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

variable "helm_file" {
  description = "Path to the Helm values file for the cluster autoscaler deployment."
  type        = string
}

variable "region" {
  description = "AWS region where the Kubernetes cluster is deployed."
  type        = string
}