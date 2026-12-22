resource "aws_iam_service_linked_role" "ecs" {
  count            = local.workspace.ecs.create_iam_service_linked_role ? 1 : 0
  aws_service_name = "ecs.amazonaws.com"
}

module "ecs_cluster" {
  for_each = { for cluster in local.workspace.ecs.clusters : cluster.name => cluster }
  #source   = "git::https://github.com/DNX-BR/terraform-aws-ecs?ref=container-insight"
  source = "./ecs_cluster"

  container_insights        = try(each.value.container_insights,false)
  create_capacity_provider = try(each.value.create_capacity_provider, false)

  name                 = each.value.name
  instance_types       = try(each.value.instance_types, [])
  instance_volume_size = try(each.value.instance_volume_size, 40)
  architecture         = try(each.value.architecture, "x86_64")
  fargate_only         = each.value.fargate_only
  kms_key_arn          = try(each.value.kms_key_arn, "")

  vpc_id             = module.network[0].vpc_id
  private_subnet_ids = module.network[0].private_subnet_ids
  public_subnet_ids  = module.network[0].public_subnet_ids
  secure_subnet_ids  = module.network[0].secure_subnet_ids

  certificate_arn        = can(each.value.certificate) ? module.acm_certificate[each.value.certificate].arn : try(each.value.certificate_arn, "")
  extra_certificate_arns = try(each.value.extra_certificate_arns, [])

  on_demand_percentage = try(each.value.on_demand_percentage, 100)
  asg_min              = try(each.value.asg_min, 1)
  asg_max              = try(each.value.asg_max, 8)
  asg_target_capacity  = try(each.value.asg_target_capacity, 70)

  spot_instance_pools  = try(each.value.spot_instance_pools, 0)

  alarm_sns_topics                    = try([local.workspace.notifications_sns_topic_arn], [])
  alarm_alb_latency_anomaly_threshold = try(each.value.alarm_alb_latency_anomaly_threshold, 0)
  alarm_prefix                        = terraform.workspace

  alb_only                                = true # prevents creating cloudfront - see terraform-aws-ecs-app-front
  alb                                     = try(each.value.alb, true)
  alb_internal                            = try(each.value.alb_internal, false)
  alb_http_listener                       = try(each.value.alb_http_listener, true)
  alb_sg_allow_test_listener              = try(each.value.alb_sg_allow_test_listener, true)
  alb_sg_allow_egress_https_world         = try(each.value.alb_sg_allow_egress_https_world, true)
  alb_enable_deletion_protection          = try(each.value.alb_enable_deletion_protection, false)
  alb_ssl_policy                          = try(each.value.alb_ssl_policy, "ELBSecurityPolicy-TLS-1-2-2017-01")
  wafv2_enable                            = true
  wafv2_managed_block_rule_groups         = try(each.value.wafv2_managed_block_rule_groups, [])
  security_group_ecs_nodes_outbound_cidrs = ["0.0.0.0/0"]
  lb_access_logs_bucket                   = try(each.value.lb_access_logs_bucket, "")
  lb_access_logs_prefix                   = ""

  enable_schedule     = try(each.value.shutdown_schedule.enabled, true)
  schedule_cron_start = try(each.value.shutdown_schedule.cron_start, "")
  schedule_cron_stop  = try(each.value.shutdown_schedule.cron_stop, "")
  time_zone   = try(each.value.shutdown_schedule.time_zone, "America/Belem")

  backup     = try(each.value.efs_backup, false)
  create_efs = try(each.value.create_efs, false)
  
  
}

module "extra_sg_rule_alb" {
  source = "./sg-extra-rules-alb"
  for_each = { for cluster in local.workspace.ecs.clusters : cluster.name => cluster }
  ecs_cluster = each.value
  security_group_id = each.value.alb_internal ? element(module.ecs_cluster[each.value.name].alb_internal_secgrp_id, 0)  : element(module.ecs_cluster[ each.value.name].alb_secgrp_id, 0)
}

data "aws_wafv2_web_acl" "default" {
  for_each = { for cluster in local.workspace.ecs.clusters : cluster.name => cluster }
  name  = "waf-${each.value.name}-web-application"
  scope = "REGIONAL"
  depends_on = [module.ecs_cluster]
}

resource "aws_cloudwatch_log_group" "default" {
  name = "aws-waf-logs-${local.workspace.account_name}"

  retention_in_days = 30
}

# resource "aws_wafv2_web_acl_logging_configuration" "default" {
#   for_each = { for cluster in local.workspace.ecs.clusters : cluster.name => cluster }

#   log_destination_configs = [aws_cloudwatch_log_group.default.arn]
#   resource_arn            = data.aws_wafv2_web_acl.default[each.value.name].arn
#   depends_on              = [aws_cloudwatch_log_group.default]
# }

data "aws_iam_policy_document" "ecs_events" {
  for_each = { for cluster in local.workspace.ecs.clusters : cluster.name => cluster }
  statement {
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:PutLogEventsBatch",
    ]

    resources = ["arn:aws:logs:${local.workspace.aws_region}:${local.workspace.aws_account_id}:log-group:/ecs/events/${each.value.name}/*:*"]

    principals {
      identifiers = ["events.amazonaws.com", "delivery.logs.amazonaws.com"]
      type        = "Service"
    }
  }
}

resource "aws_cloudwatch_log_resource_policy" "ecs_events" {
  for_each        = { for cluster in local.workspace.ecs.clusters : cluster.name => cluster }
  policy_document = data.aws_iam_policy_document.ecs_events[each.key].json
  policy_name     = "capture-ecs-events-policy-${each.value.name}"
}