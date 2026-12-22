resource "helm_release" "prometheus" {
  count            = local.workspace.prometheus.enabled ? 1 : 0
  name             = "kube-prometheus-stack"
  chart            = "kube-prometheus-stack"
  repository       = "https://prometheus-community.github.io/helm-charts"
  namespace        = "monitoring"
  create_namespace = true
  version          = try(local.workspace.prometheus.version, "45.5.0")

  values = [
    file("${path.module}/manifests/custom-values.yaml")
  ]

  set {
    name  = "prometheus.serviceAccount.annotations.eks\\.amazonaws\\.com/role-arn"
    value = aws_iam_role.prometheus_iam_role.arn
  }

  set {
    name  = "prometheus.prometheusSpec.evaluationInterval"
    value = "1m"
  }

  set {
    name  = "prometheus.prometheusSpec.scrapeInterval"
    value = "1m"
  }

  set {
    name  = "prometheus.prometheusSpec.scrapeInterval"
    value = "1m"
  }

  set {
    name  = "prometheus.prometheusSpec.resources.requests.cpu"
    value = local.workspace.prometheus.cpu
  }

  set {
    name  = "prometheus.prometheusSpec.resources.requests.memory"
    value = local.workspace.prometheus.memory
  }

  set {
    name  = "prometheus.prometheusSpec.resources.limits.cpu"
    value = local.workspace.prometheus.cpu
  }

  set {
    name  = "prometheus.prometheusSpec.resources.limits.memory"
    value = local.workspace.prometheus.memory
  }

  set {
    name  = "prometheus.prometheusSpec.storageSpec.volumeClaimTemplate.spec.volumeMode"
    value = "Filesystem"
  }


  set {
    name  = "prometheus.prometheusSpec.storageSpec.volumeClaimTemplate.spec.storageClassName"
    value = "efs-sc"
  }

  set {
    name  = "prometheus.prometheusSpec.storageSpec.volumeClaimTemplate.spec.accessModes[0]"
    value = "ReadWriteOnce"
  }

  set {
    name  = "prometheus.prometheusSpec.storageSpec.volumeClaimTemplate.spec.resources.requests.storage"
    value = local.workspace.prometheus.storage
  }

  set {
    name  = "prometheus.prometheusSpec.retentionSize"
    value = "${local.workspace.prometheus.storage}B"
  }

  ####################GRAFANA#########################################

  set {
    name  = "grafana.initChownData.enabled"
    value = false
  }

  set {
    name  = "grafana.rbac.serviceAccount.create"
    value = true
  }

  set {
    name  = "grafana.serviceAccount.name"
    value = "grafana"
  }

  set {
    name  = "grafana.serviceAccount.annotations.eks\\.amazonaws\\.com/role-arn"
    value = aws_iam_role.cloudwatch_iam_role.arn
  }

  set {
    name  = "grafana.resources.requests.cpu"
    value = local.workspace.prometheus.grafana_cpu
  }

  set {
    name  = "grafana.resources.requests.memory"
    value = local.workspace.prometheus.grafana_memory
  }

  set {
    name  = "grafana.resources.limits.cpu"
    value = local.workspace.prometheus.grafana_cpu
  }

  set {
    name  = "grafana.resources.limits.memory"
    value = local.workspace.prometheus.grafana_memory
  }

  set {
    name  = "grafana.persistence.enabled"
    value = true
  }

  set {
    name  = "grafana.persistence.accessModes[0]"
    value = "ReadWriteOnce"
  }

  set {
    name  = "grafana.persistence.storageClassName"
    value = "efs-sc"
  }

  set {
    name  = "grafana.persistence.size"
    value = local.workspace.prometheus.grafana_storage
  }

  set {
    name = "prometheus.prometheusSpec.remoteWrite[0].url"
    value = "http://mimir-distributed-nginx.monitoring.svc.cluster.local/api/v1/push"
  }

    set {
    name = "grafana.remoteWrite[0].url"
    value = "http://mimir-distributed-nginx.monitoring.svc.cluster.local/api/v1/push"
  }

}

resource "kubectl_manifest" "prometheus" {
  count      = local.workspace.prometheus.enabled ? 1 : 0
  depends_on = [helm_release.prometheus, module.load_balancer_controller]
  yaml_body = templatefile("${path.module}/manifests/grafana.yaml",
    {
      hostname   = local.workspace.prometheus.grafana_hostname,
      group_name = "${local.workspace.prometheus.load_balance_type == "internal" ? "internal" : "internet-facing"}",
      schema     = "${local.workspace.prometheus.load_balance_type == "internal" ? "internal" : "internet-facing"}"
  })
}
