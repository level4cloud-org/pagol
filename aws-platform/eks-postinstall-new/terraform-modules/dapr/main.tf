resource "helm_release" "dapr" {
  name             = "dapr"
  namespace        = "dapr-system"
  repository       = "https://dapr.github.io/helm-charts/"
  chart            = "dapr"
  version          = var.dapr_version
  create_namespace = true
  wait             = false
}