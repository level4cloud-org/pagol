locals {
  # task_role_arn = {
  #   bankeiro_app  = try(module.bankeiro[0].iam_role_bankeiro_app_arn, "")
  #   bankeiro_auth = try(module.bankeiro[0].iam_role_bankeiro_auth_arn, "")
  #   flagsmith     = try(module.iam_apps["flagsmith"].ecs_task_iam_role_arn, "")
  # }

  task_role_arn = {
    bankeiro_app  = try("", "")
    bankeiro_auth = try("", "")
    flagsmith_prod = try(module.iam_apps["flagsmith-prod"].ecs_task_iam_role_arn, "")
    flagsmith_hml  = try(module.iam_apps["flagsmith-hml"].ecs_task_iam_role_arn, "")
  }
}

module "iam_apps" {
  for_each = { for app in local.workspace.ecs.apps : app.name => app if try(app.individual_task_role, false) }
  source   = "./terraform-iam-apps"

  name                   = each.value.name
  environment_name       = local.workspace.environment_name
  policy_resource_kms    = try(each.value.kms, "*")
  policy_resource_secret = try(each.value.secret, "*")
}

module "sg_apps" {
  for_each = { for app in local.workspace.ecs.apps : app.name => app if try(app.individual_sg, false) }
  source   = "./terraform-sg-apps"

  vpc_id                                  = module.network[0].vpc_id
  environment_name                        = local.workspace.environment_name
  name                                    = each.value.name
  allow_security_group_ids                = each.value.allow_security_group_ids
  security_group_ecs_nodes_outbound_cidrs = each.value.sg_ecs_nodes_outbound_cidrs
  alb_type                                = each.value.alb_type
  cluster_name                            = each.value.cluster_name
}

module "custom_role_apps_ecs" {
  for_each         = { for app in local.workspace.ecs.apps : app.name => app if try(app.custom_role_enabled, false) == true }
  app              = each.value
  trusted_accounts = try(each.value.trusted_accounts, "")

  environment_name = local.workspace.environment_name
  ecs_name         = each.value.cluster_name
  region           = data.aws_region.current.name
  account_id       = local.workspace.aws_account_id
  source           = "./ecs_task_custom_role"
}

module "ecs_app" {
  #depends_on = [module.custom_role_apps_ecs]

  for_each       = { for app in local.workspace.ecs.apps : app.name => app }
  source         = "./ecs_app_v3" # source = "git::https://github.com/DNXLabs/terraform-aws-ecs-app.git?ref=5.7.0"

  name             = each.value.name
  image            = try(each.value.image, "dnxsolutions/nginx-hello:latest")
  container_port   = try(each.value.container_port, 80)
  port             = try(each.value.container_port, 80)
  protocol         = try(each.value.container_protocol, "HTTP")
  cpu              = try(each.value.cpu, 256)
  memory           = try(each.value.memory, 512)
  without_capacity_provider = try(each.value.without_capacity_provider, false)

  vpc_id                           = module.network[0].vpc_id
  cluster_name                     = each.value.cluster_name
  service_role_arn                 = module.ecs_cluster[each.value.cluster_name].ecs_service_iam_role_arn
  codedeploy_role_arn              = module.ecs_cluster[each.value.cluster_name].ecs_codedeploy_iam_role_arn
  create_iam_codedeployrole        = each.value.create_iam_codedeployrole
  task_role_arn                    = try(each.value.custom_role_enabled, false) ? module.custom_role_apps_ecs[each.value.name].role_arn : try(each.value.task_role_arn, "") != "" ? lookup(local.task_role_arn, try(each.value.task_role_arn, "")) : module.ecs_cluster[each.value.cluster_name].ecs_task_iam_role_arn
  
  
  #alb_listener_https_arn           = lookup(local.alb_listener_arn, try(each.value.alb_type, "EXTERNAL"), "EXTERNAL")
  alb_listener_https_arn           = each.value.alb_type == "EXTERNAL" ? try(element(module.ecs_cluster[each.value.cluster_name].alb_listener_https_arn, 0), "") : try(element(module.ecs_cluster[each.value.cluster_name].alb_internal_listener_https_arn, 0), "")
  #test_traffic_route_listener_arn  = lookup(local.alb_test_listener_arn, try(each.value.alb_type, "EXTERNAL"), "EXTERNAL")
  test_traffic_route_listener_arn  = each.value.alb_type == "EXTERNAL" ? try(element(module.ecs_cluster[each.value.cluster_name].alb_listener_test_traffic_arn, 0), "") : try(element(module.ecs_cluster[each.value.cluster_name].alb_internal_listener_test_traffic_arn, 0), "")
  codedeploy_wait_time_for_cutover = 0 # 24hrs max wait for cutover before automatically discarding deployment
  deployment_controller_type = try(each.value.deployment_controller, "CODE_DEPLOY")
  enable_codedeploy = try(each.value.enable_codedeploy, true)

  hostnames               = try(each.value.hostnames, [])
  hostname_redirects      = try(each.value.hostname_redirects, "")
  hostname_create         = try(each.value.hostname_create, false)
  alb_only                = true # cluster also need this option to disable ALB WAF
  #alb_dns_name            = lookup(local.alb_dns, try(each.value.alb_type, "EXTERNAL"), "EXTERNAL")
  alb_dns_name            = each.value.alb_type == "EXTERNAL" ? try(element(module.ecs_cluster[each.value.cluster_name].alb_dns_name, 0), "") : try(element(module.ecs_cluster[each.value.cluster_name].alb_internal_dns_name, 0), "")
  hosted_zone_id          = try(aws_route53_zone.default[each.value.hosted_zone].zone_id, "")
  hosted_zone_is_internal = try(each.value.hosted_zone_is_internal, false)
  paths                   = try(each.value.paths, ["/*"])

  healthcheck_path                          = each.value.healthcheck_path
  healthy_threshold                         = try(each.value.healthy_threshold, 3)
  healthcheck_interval                      = try(each.value.healthcheck_interval, 10)
  healthcheck_matcher                       = try(each.value.healthcheck_matcher, 200)
  healthcheck_timeout                       = try(each.value.healthcheck_timeout, 5)
  service_health_check_grace_period_seconds = try(each.value.service_health_check_grace_period_seconds, 300)

  autoscaling_cpu = try(each.value.autoscaling_cpu, true)
  autoscaling_memory = try(each.value.autoscaling_mem, false)
  autoscaling_min = try(each.value.autoscaling_min, 1)
  autoscaling_max = try(each.value.autoscaling_max, 1)
  autoscaling_custom        = try(each.value.autoscaling_custom, [])

  autoscaling_target_cpu = try(each.value.autoscaling_target_memory, 50)
  autoscaling_target_memory = try(each.value.autoscaling_target_memory, 90)

  alarm_sns_topics       = try([local.workspace.notifications_sns_topic_arn], [])
  cloudwatch_logs_export = each.value.cloudwatch_logs_export
  alarm_prefix           = terraform.workspace

  launch_type     = try(each.value.launch_type, "EC2")
  fargate_spot    = try(each.value.fargate_spot, true)
  network_mode    = try(each.value.launch_type, "EC2") == "FARGATE" ? "awsvpc" : null
  security_groups = try(each.value.launch_type, "EC2") == "FARGATE" ? try(each.value.individual_sg, false) ? [module.sg_apps[each.key].ecs_nodes_secgrp_id] : [module.ecs_cluster[each.value.cluster_name].ecs_nodes_secgrp_id] : null
  subnets         = try(each.value.launch_type, "EC2") == "FARGATE" ? module.network[0].private_subnet_ids : null

  efs_mapping      = try(each.value.efs_mapping_dir, "") != "" ? { module.ecs_cluster[each.value.cluster_name].efs_fs_id : try(each.value.efs_mapping_dir, "") } : {}
  ssm_variables    = try(each.value.ssm_variables, {})
  static_variables = try(each.value.static_variables, {})

  auth_oidc_enabled                = try(each.value.auth_oidc.enabled, false)
  auth_oidc_paths                  = try(each.value.auth_oidc.paths, [])
  auth_oidc_hostnames              = try(each.value.auth_oidc.hostnames, [])
  auth_oidc_authorization_endpoint = try(each.value.auth_oidc.authorization_endpoint, "")
  auth_oidc_client_id              = try(each.value.auth_oidc.client_id, "")
  auth_oidc_client_secret          = try(each.value.auth_oidc.client_secret, "")
  auth_oidc_issuer                 = try(each.value.auth_oidc.issuer, "")
  auth_oidc_token_endpoint         = try(each.value.auth_oidc.token_endpoint, "")
  auth_oidc_user_info_endpoint     = try(each.value.auth_oidc.user_info_endpoint, "")
  auth_oidc_session_timeout        = try(each.value.auth_oidc.session_timeout, 43200)

  cloudwatch_log_resource_policy_create = try(each.value.cloudwatch_log_resource_policy_create, false)

  tags = merge({Environment = local.configuration.environment_name}, {Resource = "ECS"}, {Name = each.value.name}, try(each.value.tags, {}))
}

resource "aws_efs_access_point" "efs_access_point" {
  for_each       = { for efs_ap in local.workspace.ecs.efs_aps : efs_ap.name => efs_ap }
  file_system_id = module.ecs_cluster[each.value.cluster_name].efs_fs_id
  tags = {
    Name = each.value.name
  }
  posix_user {
    gid = each.value.guid
    uid = each.value.uid
  }
  root_directory {
    path = each.value.root_dir
    creation_info {
      owner_gid   = each.value.guid
      owner_uid   = each.value.uid
      permissions = try(each.value.permission, 0755)
    }
  }
}
