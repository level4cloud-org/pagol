resource "helm_release" "opentelemetry_operator" {
  name             = "opentelemetry-operator"
  namespace        = "opentelemetry-operator-system"
  repository       = "https://open-telemetry.github.io/opentelemetry-helm-charts"
  chart            = "opentelemetry-operator"
  create_namespace = true
  wait             = false
}