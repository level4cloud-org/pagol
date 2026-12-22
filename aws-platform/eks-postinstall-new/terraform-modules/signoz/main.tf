resource "helm_release" "signoz" {
  name             = "signoz"
  namespace        = "platform"
  repository       = "https://charts.signoz.io"
  chart            = "signoz"
  create_namespace = true
  wait             = false
  values           = [templatefile(var.helm_file, {})]
}

resource "kubectl_manifest" "signoz" {
  count = var.elb_controller_enabled ? 1 : 0
  
  yaml_body  = templatefile(var.manifest_file,
    {
      group_name = var.ingress_type
      scheme     = var.ingress_type
      domain     = var.domain
    }
  )
}