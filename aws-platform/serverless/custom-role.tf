module "custom_role" {
  for_each             = { for role in try(local.workspace.iam_roles, []) : role.name => role }
  source               = "./custom-role"
  name                 = try(each.value.name, null)
  is_name_prefix       = try(each.value.is_name_prefix, false)
  policy_assume        = each.value.policy_assume
  policies_permissions = each.value.policies_permissions
  managed_policies     = try(each.value.managed_policies, [])
}
