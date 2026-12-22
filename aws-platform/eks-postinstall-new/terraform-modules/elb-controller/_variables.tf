variable "account_id" {
  description = "AWS account ID."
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

variable "controller_version" {
  description = "Version of the AWS Load Balancer Controller chart to be deployed."
  type        = string
}

variable "domain" {
  description = "Default domain for the external and internal load balancers."
  type        = string
}

variable "ext_alb_manifest_file" {
  description = "Path to the Kubernetes manifest file for the external Application Load Balancer (ALB)."
  type        = string
}

variable "helm_file" {
  description = "Path to the Helm values file for the AWS Load Balancer Controller deployment."
  type        = string
}

variable "int_alb_manifest_file" {
  description = "Path to the Kubernetes manifest file for the internal Application Load Balancer (ALB)."
  type        = string
}

variable "external_subdomain" {
  description = "External load balancer domain."
  type        = string
}

variable "internal_subdomain" {
  description = "Internal load balancer domain."
  type        = string  
}

variable "vpc_id" {
  description = "ID of the Virtual Private Cloud (VPC) where the ALB controller will be deployed."
  type        = string
}