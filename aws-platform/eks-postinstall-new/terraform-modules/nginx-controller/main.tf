resource "helm_release" "nginx_controller" {
  name             = "nginx-ingress"
  namespace        = "ingress-nginx"
  repository       = "https://kubernetes.github.io/ingress-nginx"
  chart            = "ingress-nginx"
  version          = var.nginx_controller_version
  wait             = false
  create_namespace = true
  values           = [templatefile(var.helm_file,
    {
      nginx_ingress_acm_arn = var.certificate_arn
    }
  )]
}