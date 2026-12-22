variable "headlamp_version" {
  description = "Version of the Headlamp chart to be deployed."
  type        = string
}

variable "headlamp_clusterrolebinding_manifest_file" {
  description = "Path to the Kubernetes ClusterRoleBinding manifest file for Headlamp (used by kubectl_manifest)."
  type        = string
}

variable "headlamp_ingress_manifest_file" {
  description = "Path to the Kubernetes Ingress manifest file for Headlamp (used by kubectl_manifest)."
  type        = string
}

variable "headlamp_helm_file" {
  description = "Path to the Helm values file for Headlamp."
  type        = string
}

variable "node_type_app" {
  description = "Architecture type of cluster node. Valid values are generalx86 and general."
  type        = string
}

variable "ingress_type" {
  description = "Ingress type of the service. Valid values are internet-facing and internal."
  type        = string
  default     = "internal"
}

variable "domain" {
  description = "Root domain for the ingress."
  type        = string
}

variable "subdomain" {
  description = "Headlamp subdomain."
  type        = string 
}

variable "cognito_id" {
  description = "Amazon Cognito user ID."
  type        = string
}

variable "oidc_client_id" {
  description = "The client identifier for the OIDC (OpenID Connect) application, used to authenticate the client with the OIDC provider."
  type        = string
}

variable "oidc_client_secret" {
  description = "The client secret for the OIDC (OpenID Connect) application, used in conjunction with the client ID to authenticate the client with the OIDC provider."
  type        = string
}

variable "cluster_name" {
  description = "Name of the Kubernetes cluster."
  type        = string
}

variable "region" {
  description = "AWS region where resources will be deployed."
  type        = string
}

variable "elb_controller_enabled" {
  description = "Flag indicating whether the ELB load balancer controller is enabled."
  type        = bool
  default     = false
}
