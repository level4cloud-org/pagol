resource "helm_release" "traefik" {
  name             = "traefik"
  namespace        = "traefik"
  repository       = "https://helm.traefik.io/traefik"
  chart            = "traefik"
  version          = var.traefik_version
  create_namespace = true
  wait             = false
  values           = [templatefile(var.helm_file, {})]
}