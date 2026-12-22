module "custom_instance_profile" {
  for_each             = { for iam_instance_profiles in try(local.workspace.iam_instance_profiles, []) : iam_instance_profiles.name => iam_instance_profiles }
  source               = "./custom-instance-profile"
  name                 = try(each.value.name, null)
  is_name_prefix       = try(each.value.is_name_prefix, false)
  policy_assume        = each.value.policy_assume
  policies_permissions = each.value.policies_permissions
  managed_policies     = try(each.value.managed_policies, [])
}
