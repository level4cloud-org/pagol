resource "aws_ses_domain_identity" "mail" {
  domain = var.domain
}

resource "aws_route53_record" "ses_verification" {
  count   = var.validate_domain ? 1 : 0
  zone_id = data.aws_route53_zone.selected[0].zone_id
  name    = "_amazonses.${aws_ses_domain_identity.mail.id}"
  type    = "TXT"
  ttl     = "600"
  records = [aws_ses_domain_identity.mail.verification_token]
}

resource "aws_ses_domain_identity_verification" "mail" {
  count  = var.validate_domain ? 1 : 0
  domain = aws_ses_domain_identity.mail.id

  depends_on = [aws_route53_record.ses_verification]
}

resource "aws_ses_domain_dkim" "mail" {
  domain = var.domain
}

resource "aws_route53_record" "dkim" {
  count   = var.validate_domain ? 3 : 0
  zone_id = data.aws_route53_zone.selected[0].zone_id
  name = format(
    "%s._domainkey.%s",
    element(aws_ses_domain_dkim.mail.dkim_tokens, count.index),
    var.domain,
  )
  type    = "CNAME"
  ttl     = "600"
  records = ["${element(aws_ses_domain_dkim.mail.dkim_tokens, count.index)}.dkim.amazonses.com"]
}

resource "aws_ses_identity_notification_topic" "bounce" {
  for_each = { for sns in var.sns_topics : sns.name => sns }

  topic_arn                = aws_sns_topic.notification[each.value.name].arn
  notification_type        = each.value.notification_type
  identity                 = aws_ses_domain_identity.mail.domain
  include_original_headers = true
}

#resource "aws_ses_identity_notification_topic" "bounce" {
#  topic_arn                = aws_sns_topic.bounce.arn
#  notification_type        = "Bounce"
#  identity                 = aws_ses_domain_identity.mail.domain
#  include_original_headers = true
#}
#
#resource "aws_ses_identity_notification_topic" "complaint" {
#  topic_arn                = aws_sns_topic.complaint.arn
#  notification_type        = "Complaint"
#  identity                 = aws_ses_domain_identity.mail.domain
#  include_original_headers = true
#}