resource "helm_release" "jaeger" {
  count = var.jaeger_enabled ? 1 : 0

  name             = "jaeger"
  namespace        = "monitoring"
  repository       = "https://jaegertracing.github.io/helm-charts"
  chart            = "jaeger"
  version          = var.jaeger_version
  create_namespace = true
  wait             = false
  values           = [templatefile(var.jaeger_helm_file, {})]
}

resource "helm_release" "jaeger_operator" {
  count = var.jaeger_operator_enabled ? 1 : 0
  
  name             = "jaeger-operator"
  namespace        = "trace"
  repository       = "https://jaegertracing.github.io/helm-charts"
  chart            = "jaeger-operator"
  create_namespace = true
  wait             = false
}