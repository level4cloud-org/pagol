variable "helm_file" {
  description = "Path to the Helm values file for Traefik chart."
  type        = string
}

variable "traefik_version" {
  description = "Version of Traefik to be deployed."
  type        = string
}