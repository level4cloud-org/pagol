resource "aws_secretsmanager_secret" "rds_proxy" {
  for_each = { for secret in var.secrets : secret.username => secret }

  name                    = "${each.value.external_consuming_secret_path}/rds-proxy"
  recovery_window_in_days = 0
  kms_key_id              = var.custom_secret_kms_key_arn
}

resource "aws_secretsmanager_secret_version" "user" {
  for_each = { for secret in var.secrets : secret.username => secret }
  secret_id = aws_secretsmanager_secret.rds_proxy[each.key].id
  secret_string = jsonencode({
    ENGINE          = var.engine
    DATABASE_HOST   = aws_db_proxy.this.endpoint
    DATABASE_USER   = each.value.username 
    DATABASE_REGION = var.region
    DATABASE_NAME   = "PLACEHOLDER"
    DATABASE_PORT   = var.port
  })

  lifecycle {
    ignore_changes = [secret_string]
  }
}

# resource "random_string" "rds_db_proxy_password" {
#   length  = 34
#   special = false
# }