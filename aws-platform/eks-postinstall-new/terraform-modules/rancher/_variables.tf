variable "domain" {
  description = "Default domain for Rancher installation."
  type        = string
}

variable "elb_controller_enabled" {
  description = "Whether ELB Controller is enabled."
  type        = bool
}

variable "helm_file" {
  description = "Path to the Helm values file for Rancher."
  type        = string
}

variable "ingress_type" {
  description = "Ingress type for Rancher. Valid values are internet-facing and internal"
  type        = string
}

variable "manifest_file" {
  description = "Path to the Kubernetes manifest file for Rancher."
  type        = string
}

variable "rancher_version" {
  description = "Version of Rancher to be deployed."
  type        = string
}

variable "subdomain" {
  description = "Rancher subdomain."
  type        = string 
}