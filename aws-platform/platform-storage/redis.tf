resource "aws_kms_key" "redis" {
  enable_key_rotation = true
  count               = local.workspace.redis_create_custom_kms.enabled ? 1 : 0
  description         = "KMS for Redis"
}

resource "aws_kms_alias" "redis" {
  count         = local.workspace.redis_create_custom_kms.enabled ? 1 : 0
  target_key_id = aws_kms_key.redis[0].id
  name          = "alias/redis"
}

resource "aws_elasticache_subnet_group" "redis" {
  count         = local.workspace.redis_create_custom_kms.enabled ? 1 : 0
  name       = "subnet-group-memory"
  subnet_ids = data.aws_subnet_ids.private_memory_db.ids
}

module "sg_redis" {
  for_each                = { for redis in try(local.workspace.redis, []) : redis.name => redis }
  source                  = "./data-security-group"
  selected_security_group = each.value.ingress_security_groups_tags
}

module "redis" {
  for_each                    = { for redis in try(local.workspace.redis, []) : redis.name => redis }
  source                      = "./elasticache"
  name                        = each.value.name
  environment                 = local.workspace.environment_name
  port                        = each.value.port
  ingress_cidr_blocks         = each.value.ingress_cidr_blocks
  ingress_security_groups     = try(module.sg_redis[each.value.name].selected_security_group, [])
  cluster_id                  = each.value.name
  engine                      = each.value.engine
  engine_version              = each.value.engine_version
  node_type                   = each.value.node_type
  parameter_group_name        = each.value.parameter_group_name
  custom_parameter_group_name = each.value.custom_parameter_group_name
  auto_minor_version_upgrade  = each.value.auto_minor_version_upgrade
  automatic_failover_enabled  = each.value.automatic_failover_enabled
  description                 = each.value.description
  at_rest_encryption_enabled  = each.value.at_rest_encryption_enabled
  transit_encryption_enabled  = each.value.transit_encryption_enabled
  auth_token                  = each.value.auth_token
  multi_az_enabled            = each.value.multi_az_enabled
  snapshot_retention_limit    = each.value.snapshot_retention_limit
  snapshot_window             = each.value.snapshot_window
  apply_immediately           = each.value.apply_immediately
  subnet_group_name           = local.workspace.redis_create_custom_kms.enabled ? aws_elasticache_subnet_group.redis[0].name : ""
  vpc_id                      = data.aws_vpc.selected.id
  kms_key                     = local.workspace.redis_create_custom_kms.enabled ? aws_kms_key.redis[0].arn : try(each.value.aws_kms_key, "")
  preferred_cache_cluster_azs = each.value.preferred_cache_cluster_azs
  family                      = each.value.family
}

