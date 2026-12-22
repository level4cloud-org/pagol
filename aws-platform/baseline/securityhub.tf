resource "aws_securityhub_account" "default" {
  count = try(local.workspace.securityhub.enabled, false) ? 1 : 0
}

resource "aws_securityhub_invite_accepter" "default" {
  count     = try(local.workspace.securityhub.enabled, false) && length(try(local.workspace.securityhub.admin_account_id, "")) != 0 ? 1 : 0
  master_id = try(local.workspace.securityhub.admin_account_id, false)
  depends_on = [
    aws_securityhub_account.default
  ]
}
