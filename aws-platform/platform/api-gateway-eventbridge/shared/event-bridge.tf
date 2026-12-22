resource "aws_cloudwatch_event_bus" "dev_event_bus" {
  name = "dev-hub-bus"
}

resource "aws_cloudwatch_event_bus" "hml_event_bus" {
  name = "hml-hub-bus"
}

resource "aws_cloudwatch_event_bus" "prod_event_bus" {
  name = "prod-hub-bus"
}

resource "aws_cloudwatch_event_rule" "dev_catch_all" {
  name = "dev-hub-bus-catch-all"

  description = "dev-hub-bus-catch-all"

  event_bus_name = aws_cloudwatch_event_bus.dev_event_bus.name

  event_pattern = jsonencode(
    {
      source = [
        "dev.pagol.operations",
        "dev.miles.money.converter",
        "dev.compras.milhas"
      ]
    }
  )
}

resource "aws_cloudwatch_event_rule" "hml_catch_all" {
  name = "hml-hub-bus-catch-all"

  description = "hml-hub-bus-catch-all"

  event_bus_name = aws_cloudwatch_event_bus.hml_event_bus.name

  event_pattern = jsonencode(
    {
      source = [
        "hml.pagol.operations",
        "hml.miles.money.converter",
        "hml.compras.milhas"
      ]
    }
  )
}

resource "aws_cloudwatch_event_rule" "prod_catch_all" {
  name = "prod-hub-bus-catch-all"

  description = "prod-hub-bus-catch-all"

  event_bus_name = aws_cloudwatch_event_bus.prod_event_bus.name

  event_pattern = jsonencode(
    {
      source = [
        "prod.pagol.operations",
        "prod.miles.money.converter",
        "prod.compras.milhas"
      ]
    }
  )
}

resource "aws_cloudwatch_event_target" "dev_sns_target" {
  event_bus_name = aws_cloudwatch_event_bus.dev_event_bus.name
  rule           = aws_cloudwatch_event_rule.dev_catch_all.name
  arn            = aws_sns_topic.dev_event_sns.arn
}

resource "aws_cloudwatch_event_target" "hml_sns_target" {
  event_bus_name = aws_cloudwatch_event_bus.hml_event_bus.name
  rule           = aws_cloudwatch_event_rule.hml_catch_all.name
  arn            = aws_sns_topic.hml_event_sns.arn
}

resource "aws_cloudwatch_event_target" "prod_sns_target" {
  event_bus_name = aws_cloudwatch_event_bus.prod_event_bus.name
  rule           = aws_cloudwatch_event_rule.prod_catch_all.name
  arn            = aws_sns_topic.prod_event_sns.arn
}

resource "aws_cloudwatch_log_group" "dev_event_bus_logs" {
  count = var.cloudwatch_logs_export ? 1 : 0

  name = "/aws/events/dev-hub-bus"

  retention_in_days = var.cloudwatch_logs_retention
}

resource "aws_cloudwatch_log_group" "hml_event_bus_logs" {
  count = var.cloudwatch_logs_export ? 1 : 0

  name = "/aws/events/hml-hub-bus"

  retention_in_days = var.cloudwatch_logs_retention
}

resource "aws_cloudwatch_log_group" "prod_event_bus_logs" {
  count = var.cloudwatch_logs_export ? 1 : 0

  name = "/aws/events/prod-hub-bus"

  retention_in_days = var.cloudwatch_logs_retention
}

data "aws_iam_policy_document" "log_policy" {
    statement {
    sid = "dev_hub_bus_log_permissions"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]

    resources = [
      "${aws_cloudwatch_log_group.dev_event_bus_logs[0].arn}:*"
    ]

    principals {
      identifiers = ["events.amazonaws.com", "delivery.logs.amazonaws.com"]
      type        = "Service"
    }

    condition {
      test     = "ArnEquals"
      values   = [aws_cloudwatch_event_rule.dev_catch_all.arn]
      variable = "aws:SourceArn"
    }
  }
  
  statement {
    sid = "hml_hub_bus_log_permissions"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]

    resources = [
      "${aws_cloudwatch_log_group.hml_event_bus_logs[0].arn}:*"
    ]

    principals {
      identifiers = ["events.amazonaws.com", "delivery.logs.amazonaws.com"]
      type        = "Service"
    }

    condition {
      test     = "ArnEquals"
      values   = [aws_cloudwatch_event_rule.hml_catch_all.arn]
      variable = "aws:SourceArn"
    }
  }

  statement {
    sid = "prod_hub_bus_log_permissions"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]

    resources = [
      "${aws_cloudwatch_log_group.prod_event_bus_logs[0].arn}:*"
    ]

    principals {
      identifiers = ["events.amazonaws.com", "delivery.logs.amazonaws.com"]
      type        = "Service"
    }

    condition {
      test     = "ArnEquals"
      values   = [aws_cloudwatch_event_rule.prod_catch_all.arn]
      variable = "aws:SourceArn"
    }
  }
}

resource "aws_cloudwatch_log_resource_policy" "all" {
  policy_document = data.aws_iam_policy_document.log_policy.json
  policy_name     = "event-hub-logs-permission-policy"
}

resource "aws_cloudwatch_event_target" "dev_event_bus_logs" {
  count = var.cloudwatch_logs_export ? 1 : 0

  rule           = aws_cloudwatch_event_rule.dev_catch_all.name
  arn            = aws_cloudwatch_log_group.dev_event_bus_logs[0].arn
  event_bus_name = aws_cloudwatch_event_bus.dev_event_bus.name
}

resource "aws_cloudwatch_event_target" "hml_event_bus_logs" {
  count = var.cloudwatch_logs_export ? 1 : 0

  rule           = aws_cloudwatch_event_rule.hml_catch_all.name
  arn            = aws_cloudwatch_log_group.hml_event_bus_logs[0].arn
  event_bus_name = aws_cloudwatch_event_bus.hml_event_bus.name
}

resource "aws_cloudwatch_event_target" "prod_event_bus_logs" {
  count = var.cloudwatch_logs_export ? 1 : 0

  rule           = aws_cloudwatch_event_rule.prod_catch_all.name
  arn            = aws_cloudwatch_log_group.prod_event_bus_logs[0].arn
  event_bus_name = aws_cloudwatch_event_bus.prod_event_bus.name
}