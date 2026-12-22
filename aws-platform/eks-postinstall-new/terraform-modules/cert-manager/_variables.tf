variable "cert_manager_version" {
  description = "Version of the cert-manager Helm chart to be deployed."
  type        = string
}

variable "helm_file" {
  description = "Path to the Helm values file for cert-manager deployment."
  type        = string
}