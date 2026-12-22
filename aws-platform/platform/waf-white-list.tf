module "waf_white_list" {
  source   = "./waf-white-list"
  for_each = { for waf in local.workspace.waf_white_list : waf.name => waf }

  name               = try(each.value.name, "default")
  description        = try(each.value.description, "")
  scope              = try(each.value.scope, "REGIONAL")
  ip_version         = try(each.value.ip_version, "IPV4")
  addresses          = each.value.addresses
  logs_enabled       = try(each.value.logs_enabled, false)
  retention_log_days = try(each.value.retention_log_days, 3)
}