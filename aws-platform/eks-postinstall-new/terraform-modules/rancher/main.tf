resource "helm_release" "rancher" {
  name             = "rancher"
  namespace        = "cattle-system"
  repository       = "https://releases.rancher.com/server-charts/latest"
  chart            = "rancher"
  version          = var.rancher_version
  wait             = false
  create_namespace = true
  values = [templatefile(var.helm_file,
    {
      subdomain = var.subdomain
      domain    = var.domain
    }
  )]
}

resource "kubectl_manifest" "rancher" {
  count = var.elb_controller_enabled ? 1 : 0
  yaml_body = templatefile(var.manifest_file,
    {
      group_name = var.ingress_type
      scheme     = var.ingress_type
      domain     = var.domain
      subdomain  = var.subdomain
    }
  )

  depends_on = [helm_release.rancher]
}