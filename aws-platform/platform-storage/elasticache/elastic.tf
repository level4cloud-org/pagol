resource "random_string" "elastic_password" {
  count   = var.auth_token ? 1 : 0
  length  = 34
  special = false
}

resource "aws_security_group" "sg_elastic" {
  name        = "redis-${var.name}-sg"
  description = "redis-${var.name}-sg"
  vpc_id      = var.vpc_id
  ingress {
    from_port       = var.port
    to_port         = var.port
    protocol        = "tcp"
    cidr_blocks     = var.ingress_cidr_blocks
    security_groups = var.ingress_security_groups
  }

  tags = {
    Name        = "redis-${var.name}-sg"
    Environment = var.environment
  }
}

resource "aws_elasticache_parameter_group" "elastic" {
  count  = var.custom_parameter_group_name.enabled ? 1 : 0
  name   = "parameter-gp-redis-${var.name}"
  family = var.family
  dynamic "parameter" {
    for_each = var.custom_parameter_group_name.parameters
    content {
      name  = parameter.value.name
      value = parameter.value.value
    }
  }

  tags = {
    Name        = var.name
    Environment = var.environment
  }

}

resource "aws_elasticache_replication_group" "elastic" {
  automatic_failover_enabled = var.automatic_failover_enabled
  #preferred_cache_cluster_azs = var.preferred_cache_cluster_azs
  replication_group_id          = var.name
  replication_group_description = var.description
  node_type                     = var.node_type
  #num_cache_clusters          = var.num_cache_clusters
  #num_node_groups             = var.num_node_groups
  parameter_group_name       = var.custom_parameter_group_name.enabled ? aws_elasticache_parameter_group.elastic[0].name : var.parameter_group_name
  port                       = var.port
  apply_immediately          = var.apply_immediately
  at_rest_encryption_enabled = var.at_rest_encryption_enabled
  transit_encryption_enabled = var.transit_encryption_enabled
  engine                     = var.engine
  engine_version             = var.engine_version
  kms_key_id                 = var.kms_key
  auth_token                 = var.auth_token ? random_string.elastic_password[0].result : null
  security_group_ids         = [aws_security_group.sg_elastic.id]
  multi_az_enabled           = var.multi_az_enabled
  snapshot_retention_limit   = var.snapshot_retention_limit
  snapshot_window            = var.snapshot_window
  auto_minor_version_upgrade = var.auto_minor_version_upgrade
  subnet_group_name          = var.subnet_group_name

  tags = {
    Name        = var.name
    Environment = var.environment
  }

}

resource "aws_ssm_parameter" "elastic" {
  count = var.auth_token ? 1 : 0
  name  = "/elastic/${var.name}/connection-info"
  value = jsonencode({
    "endpoint" : aws_elasticache_replication_group.elastic.primary_endpoint_address
    "password" : try(random_string.elastic_password[0].result,"-")
  })
  description = "Connection Configuration"
  type        = "SecureString"
  lifecycle {
    ignore_changes = [value]
  }
  tags = {
    Name        = var.name
    Environment = var.environment
  }
}
