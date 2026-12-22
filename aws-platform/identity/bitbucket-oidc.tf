module "bitbucket_oidc_role" {
  count  = local.workspace.bitbucket_oidc.enabled ? 1 : 0
  source = "git::https://github.com/DNXLabs/terraform-aws-bitbucket-oidc.git?ref=0.1.0"

  roles                 = try(local.workspace.bitbucket_oidc.roles, [])
  identity_provider_url = try(local.workspace.bitbucket_oidc.identity_provider_url, "")
  audience              = try(local.workspace.bitbucket_oidc.audience, "")
  workspace_uuid        = try(local.workspace.bitbucket_oidc.workspace_uuid, "")
}

resource "aws_iam_role_policy" "assume_role" {
  for_each = {
    for role in try(local.workspace.bitbucket_oidc.roles, []) : role.name => role
    if local.workspace.bitbucket_oidc.enabled
  }
  name_prefix = "assume-role"
  role        = each.value.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "sts:AssumeRole",
        ]
        Effect   = "Allow"
        Resource = each.value.assume_roles
      },
    ]
  })

  depends_on = [module.bitbucket_oidc_role[0]]
}

output "bitbucket_oidc_roles" {
  value = try(module.bitbucket_oidc_role[0].roles, {})
}