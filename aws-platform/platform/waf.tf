module "wafv2" {
  source   = "./wafv2"
  for_each = { for waf in local.workspace.waf : waf.name => waf }

  environment                     = local.workspace.account_name
  wafv2_name                      = try(each.value.name, "default")
  wafv2_enable                    = try(each.value.enabled, false)
  wafv2_scope                     = try(each.value.scope, "REGIONAL")
  wafv2_managed_count_rule_groups = try(each.value.rules.managed_count_rule_groups, [])
  wafv2_managed_block_rule_groups = try(each.value.rules.managed_block_rule_groups, [])
  wafv2_rate_limit_rule           = try(each.value.rules.rate_limit_rule, 0)
  wafv2_cloudwatch_logging        = try(each.value.cloudwatch.cloudwatch_logging, false)
  wafv2_cloudwatch_retention      = try(each.value.cloudwatch.cloudwatch_retention, 3)
  wafv2_create_alb_association    = try(each.value.alb_association.create_alb_association, false)
  wafv2_arn_alb_internet_facing   = try(module.ecs_cluster[each.value.cluster_name].alb_arn, [])
}

