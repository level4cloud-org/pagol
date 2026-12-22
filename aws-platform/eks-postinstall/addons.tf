# module "cluster_autoscaler" {
#   source  = "DNXLabs/eks-cluster-autoscaler/aws"
#   version = "0.1.2"
#   enabled = local.workspace.cluster_autoscaler.enabled
#   helm_chart_version = local.workspace.cluster_autoscaler.version
#   cluster_name                     = data.aws_eks_cluster.cluster.id
#   cluster_identity_oidc_issuer     = data.aws_eks_cluster.cluster.identity[0].oidc[0].issuer
#   cluster_identity_oidc_issuer_arn = local.workspace.oidc_provider_arn
#   aws_region                       = data.aws_region.current.name
#   create_namespace                 = false
# }

module "cluster_autoscaler" {
  source  = "./cluster_autoscaler"
  # version = "0.1.2"
  enabled = local.workspace.cluster_autoscaler.enabled
  helm_chart_version = local.workspace.cluster_autoscaler.version
  cluster_name                     = data.aws_eks_cluster.cluster.id
  cluster_identity_oidc_issuer     = data.aws_eks_cluster.cluster.identity[0].oidc[0].issuer
  cluster_identity_oidc_issuer_arn = local.workspace.oidc_provider_arn
  aws_region                       = data.aws_region.current.name
  create_namespace                 = false
}

module "node_termination_handler" {
  source  = "DNXLabs/eks-node-termination-handler/aws"
  version = "0.1.4"
  helm_chart_version = local.workspace.node_termination_handler.version
  enabled = local.workspace.node_termination_handler.enabled
}

module "load_balancer_controller" {
  source  = "DNXLabs/eks-lb-controller/aws"
  version = "0.7.0"
  helm_chart_version = local.workspace.load_balancer_controller.version
  enabled = local.workspace.load_balancer_controller.enabled
  cluster_name                     = data.aws_eks_cluster.cluster.id
  cluster_identity_oidc_issuer     = data.aws_eks_cluster.cluster.identity[0].oidc[0].issuer
  cluster_identity_oidc_issuer_arn = local.workspace.oidc_provider_arn
  
}

module "external_dns" {
  source  = "DNXLabs/eks-external-dns/aws"
  version = "0.2.0"
  enabled = local.workspace.external_dns.enabled
  helm_chart_version = local.workspace.external_dns.version
  cluster_name                     = data.aws_eks_cluster.cluster.id
  cluster_identity_oidc_issuer     = data.aws_eks_cluster.cluster.identity[0].oidc[0].issuer
  cluster_identity_oidc_issuer_arn = local.workspace.oidc_provider_arn

  settings = {
    "policy"        = "sync" # Modify how DNS records are sychronized between sources and providers.
    "provider"      = "aws"
    "aws.zoneType	" = "public"
    "txtOwnerId"    = local.workspace.external_dns.hostzone_id
    "domainFilters" = local.workspace.external_dns.domain
  }
}
