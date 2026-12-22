output "node_group_names" {
  description = "List of node group names."
  value       = [for k, v in local.node_groups[terraform.workspace] : k]
}

output "cluster_name" {
  description = "The name of the Amazon EKS cluster."
  value       = try(module.eks_cluster[0].cluster_name, "")
}

output "cluster_endpoint" {
  description = "The endpoint for the Amazon EKS cluster."
  value       = try(module.eks_cluster[0].cluster_endpoint, "")
}

output "aws_auth_configmap_data" {
  description = "AWS authentication ConfigMap data for the Amazon EKS cluster."
  value       = try(module.eks_cluster[0].aws_auth_configmap_data, "")
}

output "cluster_certificate_authority_data" {
  description = "The base64-encoded certificate data from the Amazon EKS cluster's certificate authority."
  value       = try(module.eks_cluster[0].cluster_certificate_authority_data, "")
}

output "cluster_oidc_provider" {
  description = "Information about the OIDC identity provider from the Amazon EKS cluster."
  value       = try(module.eks_cluster[0].oidc_provider, "")
}

output "cluster_nodes_role_id" {
  description = "The AWS Identity and Access Management (IAM) role ID associated with the Amazon EKS cluster's nodes."
  value       = try(module.eks_node_iam_role[0].name, "")
}

output "cluster_nodes_security_group_id" {
  description = "The security group ID associated with the Amazon EKS cluster's nodes."
  value       = try(module.eks_cluster[0].node_security_group_id, "")
}

output "apps_security_group_id" {
  description = "The security group ID associated with the Amazon EKS cluster's nodes."
  value       = try(module.eks_cluster[0].node_security_group_id, "")
}