data "aws_secretsmanager_secret_version" "password" {
  count = local.workspace.fsx.enabled ? 1 : 0

  secret_id = try(local.workspace.fsx.secret_name, "")
}

resource "aws_kms_key" "fsx_key" {
  count = local.workspace.fsx.enabled ? 1 : 0
  enable_key_rotation = true
  description = "fsx-${local.workspace.environment_name}"
}

resource "aws_kms_alias" "fsx_alias" {
  count = local.workspace.fsx.enabled ? 1 : 0

  name          = "alias/fsx-${local.workspace.environment_name}"
  target_key_id = aws_kms_key.fsx_key[0].key_id
}

resource "aws_security_group" "fsx_sg" {
  count = local.workspace.fsx.enabled ? 1 : 0

  name   = "fsx-${local.workspace.environment_name}"
  vpc_id = module.network[0].vpc_id
  tags = {
    Name = "fsx-${local.workspace.environment_name}"
  }
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_security_group_rule" "fsx_smb_client" {
  count = local.workspace.fsx.enabled ? 1 : 0

  description       = "from VPC"
  type              = "ingress"
  from_port         = 445
  to_port           = 445
  protocol          = "tcp"
  security_group_id = aws_security_group.fsx_sg[0].id
  cidr_blocks       = [module.network[0].cidr_block]
}

resource "aws_security_group_rule" "fsx_admin" {
  count = local.workspace.fsx.enabled ? 1 : 0

  description       = "from VPC"
  type              = "ingress"
  from_port         = 5985
  to_port           = 5985
  protocol          = "tcp"
  security_group_id = aws_security_group.fsx_sg[0].id
  cidr_blocks       = [module.network[0].cidr_block]
}

resource "aws_security_group_rule" "fsx_all_outbound" {
  count = local.workspace.fsx.enabled ? 1 : 0

  description       = "All Outbound"
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  security_group_id = aws_security_group.fsx_sg[0].id
  cidr_blocks       = ["0.0.0.0/0"]
}

resource "aws_cloudwatch_log_group" "fsx_cw" {
  count = local.workspace.fsx.enabled ? 1 : 0

  name              = "/aws/fsx/${local.workspace.environment_name}"
  retention_in_days = try(local.workspace.cloudwatch_logs_retention, 120)
}

resource "aws_fsx_windows_file_system" "fsx" {
  count = local.workspace.fsx.enabled ? 1 : 0

  kms_key_id                      = aws_kms_key.fsx_key[0].arn
  storage_capacity                = try(local.workspace.fsx.storage_capacity, 50)
  storage_type                    = try(local.workspace.fsx.storage_type, "SSD")
  subnet_ids                      = [module.network[0].private_subnet_ids[0], module.network[0].private_subnet_ids[1]]
  preferred_subnet_id             = try(local.workspace.fsx.multi_az, false) ? module.network[0].private_subnet_ids[0] : ""
  throughput_capacity             = try(local.workspace.fsx.throughput_capacity, 8)
  deployment_type                 = try(local.workspace.fsx.multi_az, false) ? "MULTI_AZ_1" : "SINGLE_AZ_2"
  security_group_ids              = [aws_security_group.fsx_sg[0].id]
  aliases                         = try(local.workspace.fsx.aliases, [])
  automatic_backup_retention_days = try(local.workspace.fsx.automatic_backup_retention_days, 0)

  self_managed_active_directory {
    dns_ips     = try(local.workspace.fsx.dns_ips, [])
    domain_name = try(local.workspace.fsx.domain_name, "")
    username    = try(local.workspace.fsx.username, "")
    password    = try(data.aws_secretsmanager_secret_version.password[0].secret_string, "")
  }

  audit_log_configuration {
    audit_log_destination             = try(local.workspace.fsx.audit_log.enabled, false) ? aws_cloudwatch_log_group.fsx_cw[0].arn : null
    file_access_audit_log_level       = try(local.workspace.fsx.audit_log.enabled, false) ? "SUCCESS_AND_FAILURE" : "DISABLED"
    file_share_access_audit_log_level = try(local.workspace.fsx.audit_log.enabled, false) ? "SUCCESS_AND_FAILURE" : "DISABLED"
  }
}
