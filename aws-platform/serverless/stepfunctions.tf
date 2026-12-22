module "state_machine" {
  for_each             = { for stepFunc in try(local.workspace.step_functions, []) : stepFunc.name => stepFunc if length(local.workspace.step_functions) > 0}
  source               = "./stepFunctions"
  name                 = try(each.value.name, null)
  json_name            = try(each.value.json_name, "")
  enviroment           = try(local.workspace.environment_name, "")
  policies_permissions = try(each.value.policies_permissions, "") 
  log_group_arn        = try(each.value.log_group_arn, "")
  log_level            = try(each.value.log_level, "OFF")
  log_include_execution_data         = try(each.value.log_include_execution_data, false)
}
