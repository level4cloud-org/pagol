resource "aws_kms_key" "rds_sql_key" {
  for_each    = { for sql_db in local.workspace.rds.sql_dbs : sql_db.name => sql_db }
  description = "${each.value.environment_name}-${each.value.name}"
  enable_key_rotation = true
}

resource "aws_kms_alias" "rds_sql_alias" {
  for_each      = { for sql_db in local.workspace.rds.sql_dbs : sql_db.name => sql_db }
  name          = "alias/rds-${local.workspace.environment_name}-${each.value.name}"
  target_key_id = aws_kms_key.rds_sql_key[each.key].key_id
}

module "rds_sql_db" {
  for_each              = { for sql_db in local.workspace.rds.sql_dbs : sql_db.name => sql_db }
  source                = "./terraform-sql-db" # "git::https://github.com/DNXLabs/terraform-aws-rds.git?ref=0.7.0"
  db_type               = "rds"
  identifier            = try(each.value.identifier, "") == "" ? "${each.value.environment_name}-${each.value.name}" : each.value.identifier
  serverlessMinCapacity = try(each.value.serverlessMinCapacity, "") # Parâmetro não necessária foi colocado apenas pra não dar erro no IAC
  serverlessMaxCapacity = try(each.value.serverlessMaxCapacity, "") # Parâmetro não necessária foi colocado apenas pra não dar erro no IAC
  name                  = each.value.name
  environment_name      = each.value.environment_name
  user                  = each.value.user
  retention             = each.value.retention
  instance_class        = each.value.instance_class
  monitoring_interval   = try(each.value.monitoring_interval, 0)
  engine                = each.value.engine
  engine_version        = each.value.engine_version
  major_engine_version  = try(each.value.major_engine_version, "")
  family                = each.value.family
  port                  = each.value.port
  allocated_storage     = each.value.allocated_storage
  apply_immediately     = each.value.apply_immediately
  snapshot_identifier   = each.value.snapshot_identifier
  skip_final_snapshot   = try(each.value.skip_final_snapshot, true)
  deletion_protection   = try(each.value.deletion_protection, false)
  storage_encrypted     = try(each.value.storage_encrypted, true)
  max_allocated_storage = try(each.value.max_allocated_storage, 0)
  storage_type          = try(each.value.storage_type, "gp2")
  multi_az              = try(each.value.multi_az, false)
  kms_key_arn           = try(each.value.storage_encrypted, true) ? try(each.value.kms_key_arn, aws_kms_key.rds_key[each.key].arn) : ""
  backup                = each.value.backup
  secret_method         = each.value.secret_method
  backup_window         = try(each.value.backup_window, "")
  preferred_backup_window = try(each.value.preferred_backup_window, "")
  enabled_cloudwatch_logs_exports = try(each.value.enabled_cloudwatch_logs_exports, [])
  maintenance_window    = try(each.value.maintenance_window, "")
  license_model         = try(each.value.license_model, null)
  timezone              = try(each.value.timezone, "Bahia Standard Time")
  character_set_name    = try(each.value.character_set_name, "SQL_Latin1_General_CP1_CI_AS")

  create_db_parameter_group  = each.value.create_db_parameter_group
  parameter_group_name       = each.value.parameter_group_name
  publicly_accessible        = try(each.value.publicly_accessible, false)
  create_db_subnet_group     = try(each.value.create_db_subnet_group, false)
  db_subnet_group_id         = module.network[0].db_subnet_group_id
  db_subnet_group_subnet_ids = try(each.value.db_subnet_group_subnet_ids, [])

  allow_security_group_ids = concat(
    [for cluster_name in try(each.value.ecs_cluster_names, []) : module.ecs_cluster[cluster_name].ecs_nodes_secgrp_id],
    local.workspace.vpn.enabled ? [try(module.openvpn[0].ecs_nodes_secgrp_id, "")] : [] # Automatically trusts the local VPN if deployed
  )

  allow_cidrs = try(each.value.allow_cidrs, [])
  vpc_id      = module.network[0].vpc_id

  tags = merge({Backup = each.value.backup}, {Environment = local.configuration.environment_name}, {Resource = "RDS"}, {Name = try(each.value.identifier, "") == "" ? "${each.value.environment_name}-${each.value.name}" : each.value.identifier}, try(each.value.tags, {}))
}

module "rds_sql_scheduler" {
  for_each   = { for sql_db in local.workspace.rds.sql_dbs : sql_db.name => sql_db if sql_db.shutdown_schedule.enabled }
  source     = "git::https://github.com/DNXLabs/terraform-aws-rds-scheduler.git?ref=1.1.0"
  enable     = each.value.shutdown_schedule.enabled
  identifier = module.rds_sql_db[each.key].identifier
  cron_stop  = each.value.shutdown_schedule.cron_stop
  cron_start = each.value.shutdown_schedule.cron_start
}

module "rds_sql_monitoring" {
  for_each         = { for sql_db in local.workspace.rds.sql_dbs : sql_db.name => sql_db if length(try(local.workspace.alarm_sns_topics, [])) > 0 }
  source           = "git::https://github.com/DNXLabs/terraform-aws-db-monitoring.git?ref=1.2.0"
  identifier       = module.rds_sql_db[each.key].identifier
  account_name     = terraform.workspace
  instance_class   = each.value.instance_class
  alarm_sns_topics = try(local.workspace.alarm_sns_topics, [])
}
