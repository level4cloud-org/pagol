variable "account_id" {
  description = "AWS account ID."
  type        = string
}

variable "cluster_endpoint" {
  description = "Endpoint URL of the Kubernetes cluster."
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
  description = "Path to the Helm values file for karpenter deployment."
  type        = string
}

variable "karpenter_version" {
  description = "Version of the karpenter Helm chart to be deployed."
  type        = string
}

variable "manifest_folder" {
  description = "Folder path containing karpenter manifests."
  type        = string
}

variable "provisioners" {
  description = "List of karpenter provisioners."
  type        = list(string)
}
