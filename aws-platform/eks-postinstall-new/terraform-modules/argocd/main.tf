resource "helm_release" "argocd" {
  name             = "argocd-cd"
  namespace        = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = var.argocd_version
  wait             = false
  create_namespace = true
  values           = [templatefile(var.argocd_helm_file,
    {
      node_type_app = var.node_type_app
    }
  )]
}

resource "helm_release" "argo_rollouts" {
  name             = "argo-rollouts"
  namespace        = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-rollouts"
  version          = var.argo_rollouts_version
  wait             = false
  create_namespace = false
  values           = [templatefile(var.argo_rollouts_helm_file,
    {
      node_type_app = var.node_type_app
    }
  )]
  
  depends_on = [ helm_release.argocd ]
}

resource "kubectl_manifest" "argocd" {
  count = var.elb_controller_enabled ? 1 : 0
  
  yaml_body  = templatefile(var.argocd_manifest_file,
    {
      group_name = var.ingress_type
      scheme     = var.ingress_type
      domain     = var.domain
      subdomain  = var.subdomain
    }
  )
  
  depends_on = [ helm_release.argocd ]
}