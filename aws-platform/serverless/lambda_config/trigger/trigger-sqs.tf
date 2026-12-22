resource "aws_lambda_event_source_mapping" "aws-lambda-trigger-sqs" {
  count = var.resource == "sqs" ? 1 : 0
  event_source_arn = format("arn:aws:sqs:%s:%s:%s", var.region, var.account_id, var.sqs_name)
  function_name    = format("arn:aws:lambda:%s:%s:function:%s", var.region, var.account_id, var.lambda_name)
  batch_size = var.batch_size
  maximum_batching_window_in_seconds = var.batch_window
  scaling_config {
    maximum_concurrency = var.max_concurrency
  }
}
