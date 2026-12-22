resource "helm_release" "falco" {
  name             = "falco"
  namespace        = "falco"
  repository       = "https://falcosecurity.github.io/charts"
  chart            = "falco"
  version          = var.falco_version
  create_namespace = true
  wait             = false
  values           = [templatefile(var.helm_file, {})]
}