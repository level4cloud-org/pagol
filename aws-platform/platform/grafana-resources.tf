resource "aws_iam_role" "shared_grafana" {
  count = local.workspace.shared_grafana.enabled ? 1 : 0

  name               = "shared-grafana-${local.workspace.org_name}"
  assume_role_policy = data.aws_iam_policy_document.shared_grafana_trust_policy[0].json
}

resource "aws_iam_policy" "shared_grafana_commom" {
  count = local.workspace.shared_grafana.enabled ? 1 : 0

  name   = "shared-grafana-commom-${local.workspace.org_name}"
  policy = data.aws_iam_policy_document.shared_grafana_commom[0].json
}

resource "aws_iam_role_policy_attachment" "shared_grafana_common" {
  count = local.workspace.shared_grafana.enabled ? 1 : 0

  role       = aws_iam_role.shared_grafana[0].name
  policy_arn = aws_iam_policy.shared_grafana_commom[0].arn
}

resource "aws_iam_policy" "shared_grafana_assume" {
  count = local.workspace.shared_grafana.enabled && local.workspace.shared_grafana.service_enabled ? 1 : 0

  name   = "shared-grafana-assume-${local.workspace.org_name}"
  policy = data.aws_iam_policy_document.shared_grafana_service[0].json
}

resource "aws_iam_policy" "shared_grafana_notification" {
  count = local.workspace.shared_grafana.enabled && local.workspace.shared_grafana.service_enabled ? 1 : 0

  name   = "shared-grafana-notification-${local.workspace.org_name}"
  policy = data.aws_iam_policy_document.shared_grafana_notification[0].json
}

resource "aws_iam_role_policy_attachment" "shared_grafana_service" {
  count = local.workspace.shared_grafana.enabled && local.workspace.shared_grafana.service_enabled ? 1 : 0

  role       = aws_iam_role.shared_grafana[0].name
  policy_arn = aws_iam_policy.shared_grafana_assume[0].arn
}

resource "aws_iam_role_policy_attachment" "shared_grafana_notification" {
  count = local.workspace.shared_grafana.enabled && local.workspace.shared_grafana.service_enabled ? 1 : 0

  role       = aws_iam_role.shared_grafana[0].name
  policy_arn = aws_iam_policy.shared_grafana_notification[0].arn
}

data "aws_iam_policy_document" "shared_grafana_trust_policy" {
  count = local.workspace.shared_grafana.enabled ? 1 : 0

  statement {
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["AROA4G22IOHYNBB7KNCA7"]
      #identifiers = ["arn:aws:iam::${local.workspace.shared_grafana.trust_account_id}:role/shared-grafana-${local.workspace.org_name}"]
    }

    actions = ["sts:AssumeRole"]
  }

  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["grafana.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = ["${local.workspace.shared_grafana.trust_account_id}"]
    }

    condition {
      test     = "StringLike"
      variable = "aws:SourceArn"
      values   = ["arn:aws:grafana:us-east-1:${local.workspace.shared_grafana.trust_account_id}:/workspaces/*"]
    }

    actions = ["sts:AssumeRole"]
  }
}

data "aws_iam_policy_document" "shared_grafana_commom" {
  count = local.workspace.shared_grafana.enabled ? 1 : 0

  statement {
    sid    = "AllowReadingMetricsFromCloudWatch"
    effect = "Allow"
    actions = [
      "cloudwatch:DescribeAlarmsForMetric",
      "cloudwatch:DescribeAlarmHistory",
      "cloudwatch:DescribeAlarms",
      "cloudwatch:ListMetrics",
      "cloudwatch:GetMetricData",
      "cloudwatch:GetInsightRuleReport"
    ]
    resources = ["*"]
  }

  statement {
    sid    = "AllowReadingLogsFromCloudWatch"
    effect = "Allow"
    actions = [
      "logs:DescribeLogGroups",
      "logs:GetLogGroupFields",
      "logs:StartQuery",
      "logs:StopQuery",
      "logs:GetQueryResults",
      "logs:GetLogEvents"
    ]
    resources = ["*"]
  }

  statement {
    sid    = "AllowReadingTagsInstancesRegionsFromEC2"
    effect = "Allow"
    actions = [
      "ec2:DescribeTags",
      "ec2:DescribeInstances",
      "ec2:DescribeRegions"
    ]
    resources = ["*"]
  }

  statement {
    sid       = "AllowReadingResourcesForTags"
    effect    = "Allow"
    actions   = ["tag:GetResources"]
    resources = ["*"]
  }
}

data "aws_iam_policy_document" "shared_grafana_service" {
  count = local.workspace.shared_grafana.enabled && local.workspace.shared_grafana.service_enabled ? 1 : 0
  statement {
    sid = "1"
    actions = [
      "sts:AssumeRole"
    ]
    resources = try([
      for account in local.workspace.shared_grafana.account_ids : "arn:aws:iam::${account}:role/shared-grafana-${local.workspace.org_name}"
    ], [])
  }
}

data "aws_iam_policy_document" "shared_grafana_notification" {
  count = local.workspace.shared_grafana.enabled && local.workspace.shared_grafana.service_enabled ? 1 : 0
  statement {
    sid = "1"
    actions = [
      "sns:Publish"
    ]
    resources = ["arn:aws:sns:*:${local.workspace.shared_grafana.trust_account_id}:grafana*"]
  }
}
