
resource "aws_wafv2_ip_set" "white_list" {
  name               = "${var.name}-white-list"
  scope              = var.scope
  ip_address_version = var.ip_version
  addresses          = var.addresses
}


resource "aws_wafv2_web_acl" "white_list" {
  name        = "waf-${var.name}-white-list"
  description = var.description
  scope       = var.scope

  default_action {
    block {}
  }

  rule {
    name     = "white-list-rule"
    priority = 1

      action {
        allow {}
      }

      statement {
        ip_set_reference_statement {
          arn = aws_wafv2_ip_set.white_list.arn
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = var.logs_enabled
        sampled_requests_enabled   = true
        metric_name                = "${var.name}-white-list"
      }
    }

  visibility_config {
    cloudwatch_metrics_enabled = var.logs_enabled
    sampled_requests_enabled   = true
    metric_name                = "waf-general"
  }  

  lifecycle {
    ignore_changes = [rule]
  }
}

resource "aws_wafv2_web_acl_logging_configuration" "white_list" {
  count                   = var.logs_enabled ? 1 : 0
  log_destination_configs = [aws_cloudwatch_log_group.white_list[0].arn]
  resource_arn            = aws_wafv2_web_acl.white_list.arn
}

resource "aws_cloudwatch_log_group" "white_list" {
  count             = var.logs_enabled ? 1 : 0
  name              = "aws-waf-logs-${var.name}"
  retention_in_days = var.retention_log_days
}
