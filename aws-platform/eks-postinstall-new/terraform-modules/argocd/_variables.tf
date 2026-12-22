variable "argocd_helm_file" {
  description = "Path to the Helm values file for ArgoCD deployment."
  type        = string
}

variable "argocd_manifest_file" {
  description = "Path to the Kubernetes manifest file for ArgoCD (used by kubectl_manifest)."
  type        = string
}

variable "argocd_version" {
  description = "Version of the ArgoCD chart to be deployed."
  type        = string
}

variable "argo_rollouts_helm_file" {
  description = "Path to the Helm values file for Argo Rollouts deployment."
  type        = string
}

variable "argo_rollouts_version" {
  description = "Version of the Argo Rollouts chart to be deployed."
  type        = string
}

variable "domain" {
  description = "Root domain for the ingress."
  type        = string
}

variable "elb_controller_enabled" {
  description = "Flag indicating whether the ELB load balancer controller is enabled."
  type        = bool
  default     = false
}

variable "ingress_type" {
  description = "Ingress type of the service. Valid values are internet-facing and internal."
  type        = string
  default     = "internal"
}

variable "node_type_app" {
  description = "Architecture type of cluster node. Valid values are generalx86 and general."
  type        = string
}

variable "subdomain" {
  description = "ArgoCD subdomain."
  type        = string 
}