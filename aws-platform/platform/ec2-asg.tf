module "ec2_asg" {
  for_each = { for ec2_asg in local.workspace.ec2_asg : ec2_asg.name => ec2_asg }
  source   = "./terraform-asg-elb"

  name             = each.value.name
  environment_name = local.workspace.environment_name

  asg = try(each.value.asg, [])

  instance_types            = try(each.value.instance_types, [])
  instance_volume_size_root = try(each.value.volume_size, 50)
  on_demand_percentage      = try(each.value.on_demand_percentage, 100)
  on_demand_base_capacity   = try(each.value.on_demand_base_capacity, 0)
  asg_min                   = try(each.value.asg_min, 1)
  asg_max                   = try(each.value.asg_max, 8)
  ec2_key_enabled           = try(each.value.ec2_key_enabled, false)

  vpc_id             = module.network[0].vpc_id
  private_subnet_ids = module.network[0].private_subnet_ids
  public_subnet_ids  = module.network[0].public_subnet_ids
  vpn_cidr           = try(each.value.vpn_cidr_blocks, [])
  cidr_blocks        = concat([module.network[0].cidr_block], try(each.value.cidr_blocks, [], try(each.value.asg.cidr_blocks, [])))

  certificate_arn        = can(each.value.certificate) ? module.acm_certificate[each.value.certificate].arn : try(each.value.certificate_arn, "")
  extra_certificate_arns = try(each.value.extra_certificate_arns, [])

  alarm_sns_topics                    = try([local.workspace.notifications_sns_topic_arn], [])
  alarm_alb_latency_anomaly_threshold = try(each.value.alarm_alb_latency_anomaly_threshold, 0)
  alarm_prefix                        = local.workspace.account_name

  alb_intenral                   = try(each.value.alb_internal, false)
  alb                            = try(each.value.alb, true)
  alb_http_listener              = try(each.value.alb_http_listener, true)
  alb_enable_deletion_protection = try(each.value.alb_enable_deletion_protection, false)
  alb_ssl_policy                 = try(each.value.alb_ssl_policy, "ELBSecurityPolicy-TLS-1-2-2017-01")
  lb_access_logs_bucket          = try(each.value.lb_access_logs_bucket, "")
  lb_access_logs_prefix          = ""

  enable_schedule     = try(each.value.enable_schedule, false)
  schedule_cron_start = try(each.value.schedule_cron_start, "")
  schedule_cron_stop  = try(each.value.schedule_cron_stop, "")
}
