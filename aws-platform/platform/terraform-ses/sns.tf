#resource "aws_sns_topic" "bounce" {
#  name = "${local.workspace.sns.bounce.name}-${local.workspace.environment_name}"
#}
#resource "aws_sns_topic_subscription" "bounce" {
#  count = length(local.workspace.sns.bounce.subscriptions)
#  topic_arn = aws_sns_topic.bounce.arn
#  protocol  = local.workspace.sns.bounce.protocol
#  endpoint  = local.workspace.sns.bounce.subscriptions[count.index]
#}
#resource "aws_sns_topic" "complaint" {
#  name = "${local.workspace.sns.complaint.name}-${local.workspace.environment_name}"
#}
#resource "aws_sns_topic_subscription" "complaint" {
#  count = length(local.workspace.sns.complaint.subscriptions)
#  topic_arn = aws_sns_topic.complaint.arn
#  protocol  = local.workspace.sns.complaint.protocol
#  endpoint  = local.workspace.sns.complaint.subscriptions[count.index]
#}

resource "aws_sns_topic" "notification" {
  for_each = { for sns in var.sns_topics : sns.name => sns }

  name = each.value.name
}

module "sns_subscriptions" {
  for_each = { for sns in var.sns_topics : sns.name => sns }

  source    = "./sns-subscription"
  topic_arn = aws_sns_topic.notification[each.value.name].arn
  protocol  = each.value.protocol
  endpoints = each.value.subscriptions
}
