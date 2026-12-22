variable "falco_version" {
  description = "Version of the Falco Helm chart to be deployed."
  type        = string
}

variable "helm_file" {
  description = "Path to the Helm values file for Falco deployment."
  type        = string
}