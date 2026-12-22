variable "domain" {
  description = "Root domain for Signoz deployment."
  type        = string
}

variable "elb_controller_enabled" {
  description = "Whether ELB Controller is enabled."
  type        = bool
}

variable "helm_file" {
  description = "Path to the Helm values file."
  type        = string
}

variable "ingress_type" {
  description = "Ingress type for Signoz. Valid values are internet-facing and internal."
  type        = string
}

variable "manifest_file" {
  description = "Path to the Kubernetes manifest file."
  type        = string
}

variable "subdomain" {
  description = "Signoz subdomain."
  type        = string 
}