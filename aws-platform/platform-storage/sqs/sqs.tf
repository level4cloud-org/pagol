resource "aws_sqs_queue" "sqs" {
  kms_master_key_id           = var.kms_key
  name                        = var.name
  fifo_queue                  = var.fifo_queue
  content_based_deduplication = var.content_based_deduplication
  visibility_timeout_seconds  = var.visibility_timeout_seconds
  tags = {
    Name        = var.name
    Environment = var.environment
  }
  redrive_policy  = var.sqs_dlq.enabled ? jsonencode({
                      #"deadLetterTargetArn" = "arn:aws:sqs:${var.aws_region}:${var.aws_account}:${try(var.sqs_dlq.deadLetterTargetName, "")}",
                      "deadLetterTargetArn" = try(var.sqs_dlq.deadLetterTargetArn, ""),
                      "maxReceiveCount" = var.sqs_dlq.maxReceiveCount
                    }) : ""
}

resource "aws_sqs_queue_policy" "sqs" {
  count     = var.policy.enabled ? 1 : 0
  queue_url = aws_sqs_queue.sqs.id

  policy = <<POLICY
  {
    "Version": "2012-10-17",
    "Statement": ${jsonencode(var.policy.Statement)}
  }
  POLICY
}

resource "aws_sns_topic_subscription" "sqs" {
  count               = length(var.sns_subscribers)
  topic_arn           = element(var.sns_subscribers,count.index)
  protocol            = "sqs"
  endpoint            = aws_sqs_queue.sqs.arn

  lifecycle {
    ignore_changes = [filter_policy]
  }
}

resource "aws_lambda_event_source_mapping" "trigger" {
  count   = try(var.enable_lambda_trigger, false) ? 1 : 0
  event_source_arn = aws_sqs_queue.sqs.arn
  function_name    = "arn:aws:lambda:${var.aws_region}:${var.aws_account}:function:${var.lambda_function_name}"
}