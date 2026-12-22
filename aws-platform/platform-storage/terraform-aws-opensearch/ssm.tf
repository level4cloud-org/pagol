resource "random_password" "opensearch_password" {
  length  = 16
  special = true
  min_upper = 1
  min_numeric = 1
  min_lower = 1
  min_special = 1
  override_special = "!"

}

locals {
  secrets = {
    endpoint        = aws_opensearch_domain.es.endpoint
    kibana          = aws_opensearch_domain.es.kibana_endpoint
    username        = var.username
    password        = random_password.opensearch_password.result
  }
  opensearch_secret = local.secrets
}

resource "aws_ssm_parameter" "elasticsearch" {
  name        = "/opensearch/${var.name}/config"
  description = "Openearch"
  type        = "String"
  value       = jsonencode(local.opensearch_secret)
}
