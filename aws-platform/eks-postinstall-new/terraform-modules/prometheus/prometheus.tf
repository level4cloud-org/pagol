resource "helm_release" "prometheus" {
  name             = "kube-prometheus-stack"
  namespace        = "monitoring"
  repository       = "https://prometheus-community.github.io/helm-charts"
  chart            = "kube-prometheus-stack"
  version          = var.prometheus_version
  wait             = false
  create_namespace = true
  values = [templatefile(var.prometheus_helm_file,
    {
      node_type_monitoring       = var.node_type_monitoring
      prometheus_retention       = var.prometheus_retention
      prometheus_requests_cpu    = var.prometheus_requests.cpu
      prometheus_requests_memory = var.prometheus_requests.memory
      prometheus_limits_cpu      = var.prometheus_limits.cpu
      prometheus_limits_memory   = var.prometheus_limits.memory
      storage_class              = var.storage_class
      prometheus_storage         = var.prometheus_storage
      prometheus_retention_size  = var.prometheus_retention_size
      grafana_role               = aws_iam_role.grafana.arn
      grafana_requests_cpu       = var.grafana.requests.cpu
      grafana_requests_memory    = var.grafana.requests.memory
      grafana_limits_cpu         = var.grafana.limits.cpu
      grafana_limits_memory      = var.grafana.limits.memory
      grafana_storage            = var.grafana.storage
    }
  )]

  # PROMETHEUS CONDITIONAL VALUE
  dynamic "set" {
    for_each = var.mimir_enabled ? [1] : []
    content {
      name  = "prometheus.prometheusSpec.remoteWrite.0.url"
      value = "http://mimir-distributed-nginx.monitoring.svc.cluster.local/api/v1/push"
    }
  }


  # GRAFANA CONDITIONAL VALUES
  dynamic "set" {
    for_each = var.grafana.grafana_ini.enabled ? [1] : []
    content {
      name  = "grafana.grafana\\.ini"
      value = jsonencode(local.grafana_ini)
    }
  }
}

resource "kubectl_manifest" "grafana" {
  count = var.elb_controller_enabled ? 1 : 0

  yaml_body = templatefile(var.grafana_manifest_file,
    {
      group_name = var.grafana.ingress_type
      scheme     = var.grafana.ingress_type
      subdomain  = var.grafana.subdomain
      domain     = var.domain
    }
  )
}

data "aws_iam_policy_document" "grafana" {
  version = "2012-10-17"

  statement {
    actions = [
      "cloudwatch:DescribeAlarmsForMetric",
      "cloudwatch:DescribeAlarmHistory",
      "cloudwatch:DescribeAlarms",
      "cloudwatch:ListMetrics",
      "cloudwatch:GetMetricData",
      "cloudwatch:GetInsightRuleReport"
    ]
    resources = ["*"]
    effect    = "Allow"
  }

  statement {
    actions = [
      "logs:DescribeLogGroups",
      "logs:GetLogGroupFields",
      "logs:StartQuery",
      "logs:StopQuery",
      "logs:GetQueryResults",
      "logs:GetLogEvents"
    ]
    resources = ["*"]
    effect    = "Allow"
  }

  statement {
    actions = [
      "ec2:DescribeTags",
      "ec2:DescribeInstances",
      "ec2:DescribeRegions"
    ]
    resources = ["*"]
    effect    = "Allow"
  }

  statement {
    actions = [
      "tag:GetResources"
    ]
    resources = ["*"]
    effect    = "Allow"
  }
}

resource "aws_iam_policy" "grafana" {
  name        = "${var.cluster_name}-grafana-cloudwatch"
  path        = "/"
  description = "Policy for grafana cloudwatch"
  policy      = data.aws_iam_policy_document.grafana.json
}

data "aws_iam_policy_document" "grafana_assume" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type = "Federated"
      identifiers = [
        "arn:aws:iam::${var.account_id}:oidc-provider/${var.cluster_oidc_client_id}"
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.cluster_oidc_client_id}:sub"
      values   = ["system:serviceaccount:monitoring:kube-prometheus-stack-grafana"]
    }

    effect = "Allow"
  }
}

resource "aws_iam_role" "grafana" {
  name               = "${var.cluster_name}-grafana-cloudwatch"
  assume_role_policy = data.aws_iam_policy_document.grafana_assume.json
}

resource "aws_iam_role_policy_attachment" "grafana" {
  role       = aws_iam_role.grafana.name
  policy_arn = aws_iam_policy.grafana.arn
}

############## LOCALS ##############

locals {
  grafana_ini = {
    server = {
      root_url = try(var.grafana.grafana_ini.server.root_url, "")
    }
    "auth.azuread" = {
      name          = try(var.grafana.grafana_ini.auth_azuread.name, "")
      enabled       = try(var.grafana.grafana_ini.auth_azuread.enabled, "")
      allow_sign_up = try(var.grafana.grafana_ini.auth_azuread.allow_sign_up, "")
      client_id     = try(var.grafana.grafana_ini.auth_azuread.client_id, "")
      client_secret = try(var.grafana.grafana_ini.auth_azuread.client_secret, "")
      scopes        = try(var.grafana.grafana_ini.auth_azuread.scopes, "")
      auth_url      = try(var.grafana.grafana_ini.auth_azuread.auth_url, "")
      token_url     = try(var.grafana.grafana_ini.auth_azuread.token_url, "")
    }
  }
}