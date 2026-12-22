module "emr" {
  for_each                                        = { for emr in local.workspace.emr : emr.name => emr }
  source                                          = "./emr"
  name                                            = each.value.name
  environment                                     = local.workspace.environment_name
  release_label                                   = each.value.release_label
  type                                            = each.value.type
  network_configuration_subnet_ids                = []
  security_group_ids                              = []
  policy                                          = try(each.value.policy, "")
  initial_capacity_type                           = each.value.initial_capacity_type
  worker_count                                    = each.value.worker_count
  worker_configuration_cpu                        = each.value.worker_configuration_cpu
  worker_configuration_disk                       = each.value.worker_configuration_disk
  worker_configuration_memory                     = each.value.worker_configuration_memory
  maximum_capacity_cpu                            = each.value.maximum_capacity_cpu
  maximum_capacity_disk                           = each.value.maximum_capacity_disk
  maximum_capacity_memory                         = each.value.maximum_capacity_memory
  auto_start_configuration_enabled                = each.value.auto_start_configuration_enabled
  auto_stop_configuration_auto_stop_configuration = each.value.auto_stop_configuration_auto_stop_configuration
  auto_stop_configuration_idle_timeout_minutes    = each.value.auto_stop_configuration_idle_timeout_minutes
}

