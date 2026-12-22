# Policy
data "aws_iam_policy_document" "grafana_doc" {
  statement {
      sid = "AllowReadingMetricsFromCloudWatch"
      effect = "Allow"
      actions = [
        "cloudwatch:DescribeAlarmsForMetric",
        "cloudwatch:DescribeAlarmHistory",
        "cloudwatch:DescribeAlarms",
        "cloudwatch:ListMetrics",
        "cloudwatch:GetMetricStatistics",
        "cloudwatch:GetMetricData",
        "cloudwatch:GetInsightRuleReport"
      ]
      resources = ["*"]
    }
    statement {
      sid = "AllowReadingLogsFromCloudWatch"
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
      sid = "AllowReadingTagsInstancesRegionsFromEC2"
      effect = "Allow"
      actions = ["ec2:DescribeTags", "ec2:DescribeInstances", "ec2:DescribeRegions"]
      resources = ["*"]
    }
    statement {
      sid= "AllowReadingResourcesForTags"
      effect= "Allow"
      actions = ["tag:GetResources"]
      resources = ["*"]
    }
  
}
resource "aws_iam_policy" "grafana_poli" {
  name        = "${data.aws_eks_cluster.cluster.id}-cloudwatch-policy-${local.workspace.cluster_name}"
  path        = "/"
  description = "Policy for cloudwatchs "
  policy      = data.aws_iam_policy_document.grafana_doc.json
}

# Role
data "aws_iam_policy_document" "cloudwatch_assume_role_doc" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [replace(data.aws_eks_cluster.cluster.identity[0].oidc[0].issuer, "https:/", "arn:aws:iam::${local.workspace.aws.account_id}:oidc-provider")]
    }
    condition {
      test     = "StringEquals"
      variable = "${replace(data.aws_eks_cluster.cluster.identity[0].oidc[0].issuer, "https://", "")}:sub"
      values = [
        "system:serviceaccount:monitoring:grafana",
      ]
    }    
    effect = "Allow"
  }
}


resource "aws_iam_role" "cloudwatch_iam_role" {
  name               = "${data.aws_eks_cluster.cluster.id}-cloudwatch-poli-${local.workspace.cluster_name}"
  assume_role_policy = data.aws_iam_policy_document.cloudwatch_assume_role_doc.json
}

resource "aws_iam_role_policy_attachment" "cloudwatch_role_pol_att" {
  role       = aws_iam_role.cloudwatch_iam_role.name
  policy_arn = aws_iam_policy.grafana_poli.arn
}
