resource "aws_s3_bucket_notification" "aws-lambda-trigger-s3" {
  for_each = { for s3 in try(var.s3_trigger, []) : s3.name => s3 }
  bucket   = each.value.bucket_id
  lambda_function {
    lambda_function_arn = aws_lambda_function.lambda.arn
    events              = each.value.events
    filter_suffix = try(each.value.suffix, "")
    #events              = ["s3:ObjectCreated:*", "s3:ObjectRemoved:*"]
  }
}

resource "aws_lambda_permission" "s3" {
  for_each = { for s3 in try(var.s3_trigger, []) : s3.name => s3 }
  statement_id  = "AllowS3Invoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.lambda.arn
  principal     = "s3.amazonaws.com"
  source_arn    = format("arn:aws:s3:::%s",each.value.bucket_id)
}
