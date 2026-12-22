resource "aws_sns_topic_subscription" "sns_subscriptions" {
  for_each = toset(var.endpoints)

  topic_arn = var.topic_arn
  protocol  = var.protocol
  endpoint  = each.value
}