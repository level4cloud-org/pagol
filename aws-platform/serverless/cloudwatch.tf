module "cloudwatch" {
  count                 = try(local.workspace.cloudwatch.enabled, false) ? 1 : 0
  source                = "./cloudwatch"

  custom_log_groups     = try(local.workspace.cloudwatch.custom_log_groups, [])
}
