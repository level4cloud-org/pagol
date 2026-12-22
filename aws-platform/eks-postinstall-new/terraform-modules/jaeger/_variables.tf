variable "jaeger_enabled" {
  description = "Flag indicating whether Jaeger is enabled."
  type        = bool
}

variable "jaeger_helm_file" {
  description = "Path to the Helm values file for Jaeger deployment."
  type        = string
}

variable "jaeger_operator_enabled" {
  description = "Flag indicating whether Jaeger Operator is enabled."
  type        = bool
}

variable "jaeger_version" {
  description = "Version of the Jaeger Helm chart to be deployed."
  type        = string
}