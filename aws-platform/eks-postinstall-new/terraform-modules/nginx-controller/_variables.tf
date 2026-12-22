variable "certificate_arn" {
  description = "ARN of the ACM certificate for Nginx Ingress Controller."
  type        = string
}

variable "helm_file" {
  description = "Path to the Helm values file for Nginx Ingress Controller."
  type        = string
}

variable "nginx_controller_version" {
  description = "Version of the Nginx Ingress Controller Helm chart to be deployed."
  type        = string
}