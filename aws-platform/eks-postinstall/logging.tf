resource "aws_s3_bucket" "logging" {
  bucket_prefix = "logging"    
  acl = "private"
  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        sse_algorithm = "AES256"
      }
    }
  }
}

resource "helm_release" "logging" {
  count            = local.workspace.logging-operator.enabled ? 1 : 0
  name             = "logging-operator"
  chart            = "logging-operator"
  repository       = "https://kubernetes-charts.banzaicloud.com"
  namespace        = "monitoring"
  create_namespace = true
  version          = try(local.workspace.logging-operator.version,"6.24.1")

  # set {
  #   name  = "resources.requests.cpu"
  #   value = true
  # }

  #  set {
  #   name  = "resources.requests.memory"
  #   value = true
  # }

  # set {
  #   name  = "resources.limits.cpu"
  #   value = true
  # }

  #  set {
  #   name  = "resources.limits.memory"
  #   value = true
  # }
  
}

  resource "kubectl_manifest" "logging-operator-logging" {
  count      = local.workspace.logging-operator.enabled ? 1 : 0
  depends_on = [helm_release.logging]
  yaml_body  = templatefile("${path.module}/manifests/logging.yaml", 
   {})
}

  resource "kubectl_manifest" "logging-operator-event" {
  count      = local.workspace.logging-operator.enabled ? 1 : 0
  depends_on = [helm_release.logging]
  yaml_body  = templatefile("${path.module}/manifests/event-tailer.yaml", 
   {})
}

resource "kubectl_manifest" "output_loki" {
  for_each   = {for service in local.workspace.logging-operator.output_loki: service.namespace => service}
  depends_on = [helm_release.prometheus, module.load_balancer_controller]
  yaml_body = templatefile("${path.module}/manifests/output-loki.yaml",
    {
      name      = each.value.name,
      namespace = each.value.namespace,
  })
}

resource "kubectl_manifest" "output_s3" {
  for_each   = {for service in local.workspace.logging-operator.output_s3: service.namespace => service}
  depends_on = [helm_release.prometheus, module.load_balancer_controller]
  yaml_body = templatefile("${path.module}/manifests/output-s3.yaml",
    {
      name      = each.value.name,
      namespace = each.value.namespace,
      s3_bucket = aws_s3_bucket.logging.id,
      s3_region = local.workspace.aws_region  })
}

resource "kubectl_manifest" "flow" {
  for_each   = {for service in local.workspace.logging-operator.flow: service.namespace => service}
  depends_on = [helm_release.prometheus, module.load_balancer_controller, kubectl_manifest.output_loki, kubectl_manifest.output_s3]
  yaml_body = templatefile("${path.module}/manifests/flow.yaml",
    {
      name      = each.value.name,
      namespace = each.value.namespace,
      output_loki = "output-loki",
      output_s3 = "output-s3"
  })
}