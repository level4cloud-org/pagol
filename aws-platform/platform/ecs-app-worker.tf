
module "custom_role_apps_ecs_worker" {
  for_each         = { for app in local.workspace.ecs.workers : app.name => app if try(app.custom_role_enabled, false) == true }
  app              = each.value
  account_id       = local.workspace.aws_account_id
  environment_name = local.workspace.environment_name
  ecs_name         = each.value.cluster_name
  region           = data.aws_region.current.name
  source           = "./ecs_task_custom_role"
}


module "ecs_app_worker" {
  depends_on = [module.custom_role_apps_ecs_worker]
  for_each   = { for worker in local.workspace.ecs.workers : worker.name => worker }
  source     = "./ecs_app_worker" # "git::https://github.com/DNXLabs/terraform-aws-ecs-app-worker.git?ref=2.3.0"

  vpc_id           = module.network[0].vpc_id
  cluster_name     = each.value.cluster_name
  service_role_arn = module.ecs_cluster[each.value.cluster_name].ecs_service_iam_role_arn
  task_role_arn    = try(each.value.custom_role_enabled, false) ? module.custom_role_apps_ecs_worker[each.value.name].role_arn : module.ecs_cluster[each.value.cluster_name].ecs_task_iam_role_arn
  desired_count    = each.value.desired_count
  cpu              = try(each.value.cpu, 256)
  memory           = try(each.value.memory, 512)

  name                                    = each.value.name
  alarm_sns_topics                        = try([local.workspace.notifications_sns_topic_arn], [])
  alarm_prefix                            = each.value.alarm_prefix
  cloudwatch_logs_export                  = each.value.cloudwatch_logs_export
  log_subscription_filter_enabled         = false
  log_subscription_filter_role_arn        = ""
  log_subscription_filter_destination_arn = ""

  without_capacity_provider = try(each.value.without_capacity_provider, false)

  launch_type     = try(each.value.launch_type, "EC2")
  fargate_spot    = try(each.value.fargate_spot, true)
  network_mode    = try(each.value.launch_type, "EC2") == "FARGATE" ? "awsvpc" : null
  security_groups = try(each.value.launch_type, "EC2") == "FARGATE" ? [module.ecs_cluster[each.value.cluster_name].ecs_nodes_secgrp_id] : null
  subnets         = try(each.value.launch_type, "EC2") == "FARGATE" ? module.network[0].private_subnet_ids : null

  tags = merge({Environment = local.configuration.environment_name}, {Resource = "ECS"}, {Name = each.value.name}, try(each.value.tags, {}))
}
