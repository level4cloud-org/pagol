resource "aws_cloudwatch_log_group" "serverless" {
  for_each          = { for log_group in var.custom_log_groups : log_group.name => log_group }

  name              = each.value.name
  retention_in_days = try(each.value.retention_in_days, 0)
}
