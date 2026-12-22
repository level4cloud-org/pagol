module "ses_domain" {
  for_each = { for ses in try(local.workspace.ses, []) : ses.domain => ses }

  source          = "./terraform-ses"
  domain          = each.value.domain
  validate_domain = each.value.validate_domain
  sns_topics      = each.value.sns_topics
}