resource "aws_db_proxy" "this" {
  name                   = var.name
  debug_logging          = var.debug_logging
  engine_family          = var.engine_family
  idle_client_timeout    = var.idle_client_timeout
  require_tls            = var.require_tls
  role_arn               = aws_iam_role.this.arn 
  vpc_security_group_ids = [aws_security_group.rds_proxy.id]
  vpc_subnet_ids         = var.vpc_subnet_ids

  dynamic "auth" {
    for_each = var.secrets
    content {
      auth_scheme               = var.auth_scheme
      description               = try(auth.value.description, "")
      iam_auth                  = var.iam_auth
      secret_arn                = auth.value.arn
    }
  }

  depends_on = [aws_cloudwatch_log_group.this]
}

resource "aws_db_proxy_default_target_group" "this" {
  db_proxy_name = aws_db_proxy.this.name

  # connection_pool_config {
  #   connection_borrow_timeout    = var.connection_borrow_timeout
  #   init_query                   = var.init_query
  #   max_connections_percent      = var.max_connections_percent
  #   max_idle_connections_percent = var.max_idle_connections_percent
  #   session_pinning_filters      = var.session_pinning_filters
  # }
}

resource "aws_db_proxy_target" "db_instance" {
  count                  = var.db_instance_identifier != "" ? 1 : 0
  db_proxy_name          = aws_db_proxy.this.name
  target_group_name      = aws_db_proxy_default_target_group.this.name
  db_instance_identifier = var.db_instance_identifier
}

resource "aws_db_proxy_target" "db_cluster" {
  count                  = var.db_cluster_identifier != "" ? 1 : 0
  db_proxy_name          = aws_db_proxy.this.name
  target_group_name      = aws_db_proxy_default_target_group.this.name
  db_cluster_identifier  = var.db_cluster_identifier
}

resource "aws_db_proxy_endpoint" "this" {
  for_each = { for endpoint in var.endpoints : endpoint.name => endpoint }

  db_proxy_name          = aws_db_proxy.this.name
  db_proxy_endpoint_name = each.value.name
  vpc_subnet_ids         = var.vpc_subnet_ids
  vpc_security_group_ids = [aws_security_group.rds_proxy.id]
  target_role            = each.value.target_role
}