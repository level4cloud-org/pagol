resource "aws_kms_key" "secretsmanager_key" {
  enable_key_rotation = true
  description = "alias/secretsmanager"
}

resource "aws_kms_alias" "secretsmanager_alias" {
  name          = "alias/secretsmanager"
  target_key_id = aws_kms_key.secretsmanager_key.key_id
}

resource "aws_secretsmanager_secret" "secretsmanager" {
  for_each = { for secret in local.workspace.secrets : secret.name => secret }

  name                    = each.value.name
  description             = try(each.value.description, null)
  kms_key_id              = aws_kms_key.secretsmanager_key.id
  recovery_window_in_days = 0
}