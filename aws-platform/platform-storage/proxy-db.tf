module "rds_proxy" {
    for_each                    = { for proxy in local.workspace.rds_proxy : proxy.name => proxy }
    source                      = "./rds-proxy"
    account_id                  = local.workspace.aws_account_id
    name                        = each.value.name
    engine_family               = each.value.engine_family
    debug_logging               = each.value.debug_logging
    idle_client_timeout         = try(each.value.idle_client_timeout, 1800)
    require_tls                 = try(each.value.require_tls, true)
    vpc_subnet_ids              = try(each.value.vpc_subnet_ids, data.aws_subnet_ids.secure.ids)
    vpc_id                      = data.aws_vpc.selected.id
    db_instance_identifier      = try(each.value.db_instance_identifier, "")
    db_cluster_identifier       = try(each.value.db_cluster_identifier, "")
    cidr_blocks                 = each.value.allow_cidrs
    allow_security_groups       = try(each.value.allow_security_groups, [])
    db_proxy_endpoints          = each.value.endpoints
    log_group_retention_in_days = try(each.value.log_group_retention_in_days, 30)
    log_group_kms_key_id        = try(each.value.log_group_kms_key_id, null)
    port                        = try(each.value.port, 5432)
    secrets                     = each.value.secrets 
    endpoints                   = try(each.value.endpoints, [])
    iam_auth                    = each.value.iam_auth == true ? "REQUIRED" : "DISABLED"
    auth_scheme                 = try(each.value.auth_scheme, "SECRETS")
    target_db_security_groups   = try(toset(tolist(each.value.target_db_security_groups)), {})
    engine                      = each.value.engine
    region                      = local.workspace.aws_region
    custom_secret_kms_key_arn = try(each.value.custom_secret_kms_key_arn, null)
}

