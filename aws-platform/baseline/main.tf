# resource "aws_ebs_encryption_by_default" "default" {
#   enabled = local.configuration.ebs_encryption_by_default
# }


# module "security_hub" {
#   count  = local.configuration.security_hub.enabled ? 1 : 0
#   source = "./terraform-modules/security-hub-accepter"

#   admin_account_id = local.configuration_root.accounts.value.audit.id
# }


# module "sns_topic_notifications" {
#   source = "./terraform-modules/sns-topic-notifications"

#   account_id = data.aws_caller_identity.current.account_id
#   org_name   = local.configuration_root.organization_name.value
# }


# module "lambda_notifications" {
#   count  = local.configuration.notifications.enabled ? 1 : 0
#   source = "./terraform-modules/lambda-notifications"

#   endpoint_type  = local.configuration.notifications.endpoint_type
#   webhook_google = local.configuration.notifications.webhook_google
#   webhook_teams  = local.configuration.notifications.webhook_teams
#   slack_channel  = local.configuration.notifications.slack_channel
#   slack_token    = local.configuration.notifications.slack_token
#   log_only       = local.configuration.notifications.log_only
#   sns_topic_arn  = module.sns_topic_notifications.arn
# }


# module "guardduty" {
#   count  = local.configuration.guardduty.enabled ? 1 : 0
#   source = "./terraform-modules/guardduty-accepter"

#   admin_account_id         = local.configuration_root.accounts.value.audit.id
#   enable_notifications     = local.configuration.guardduty.enable_notifications
#   notification_lambda_name = try(module.lambda_notifications[0].lambda_arn, null)
#   notification_lambda_arn  = try(module.lambda_notifications[0].lambda_arn)
#   logs_retention_in_days   = local.configuration.guardduty.logs_retention_in_days
# }


# module "config" {
#   count  = local.configuration.config.enabled ? 1 : 0
#   source = "./terraform-modules/config"

#   org_name             = local.configuration_root.organization_name.value
#   region               = local.configuration.aws_region
#   account_id           = data.aws_caller_identity.current.account_id
#   enable_global_config = local.configuration.config.enable_global_config
# }


# module "cloudtrail" {
#   count  = local.configuration.cloudtrail.enabled ? 1 : 0
#   source = "./terraform-modules/cloudtrail"

#   org_name                    = local.configuration_root.organization_name.value
#   region                      = local.configuration.aws_region
#   account_id                  = data.aws_caller_identity.current.account_id
#   enable_global_events        = local.configuration.cloudtrail.enable_global_events
#   event_selectors             = local.configuration.cloudtrail.event_selectors
#   kms_key_arn                 = data.terraform_remote_state.audit.outputs.cloudtrail_kms_key_arn
#   log_group_retention_in_days = local.configuration.cloudtrail.logs_retention_in_days
# }


# module "cloudtrail_alarms" {
#   count  = local.configuration.cloudtrail.enabled && local.configuration.cloudtrail.enable_alarms ? 1 : 0
#   source = "./terraform-modules/cloudtrail-alarms"

#   org_name      = local.configuration_root.organization_name.value
#   account_id    = data.aws_caller_identity.current.account_id
#   env           = terraform.workspace
#   sns_topic_arn = module.sns_topic_notifications.arn

#   depends_on = [ module.cloudtrail ]
# }


module "kms_bucket_logging" {
  source = "./terraform-modules/kms-bucket-logging"

  env    = local.configuration.environment_name
}


module "bucket_logging" {
  source = "./terraform-modules/bucket-logging"

  org_name               = local.configuration.organization_name
  region                 = local.configuration.aws_region
  logs_retention_in_days = local.configuration.buckets.logging.logs_retention_in_days
  bucket_kms_key_arn     = module.kms_bucket_logging.kms_key_arn
  env                    = local.configuration.environment_name
}


# module "bucket_alb_access_logs" {
#   count  = local.configuration.buckets.alb_access_logs.enabled ? 1 : 0
#   source = "./terraform-modules/bucket-alb-access-logs"

#   org_name               = local.configuration_root.organization_name.value
#   region                 = local.configuration.aws_region
#   logs_retention_in_days = local.configuration.buckets.alb_access_logs.logs_retention_in_days
#   enable_bucket_logging  = local.configuration.buckets.alb_access_logs.enable_bucket_logging
#   target_bucket_logging  = module.bucket_logging.bucket_name
#   bucket_kms_key_arn     = module.kms_bucket_logging.kms_key_arn
#   env                    = terraform.workspace
# }