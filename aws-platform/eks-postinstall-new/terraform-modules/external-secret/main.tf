resource "helm_release" "external_secret" {
  name       = "k8s-external-secrets"
  namespace  = "kube-system"
  repository = "https://charts.external-secrets.io"
  chart      = "external-secrets"
  version    = var.external_secret_version
  wait       = false
}