# resource "aws_s3_bucket_notification" "aws-lambda-trigger-s3" {
#   count = var.resource == "s3" ? 1 : 0
#   bucket = var.bucket_name
#   lambda_function {
#     lambda_function_arn = format("arn:aws:lambda:us-east-1:%s:function:%s", var.account_id, var.lambda_name)
#     events              = var.events
#   }
# }

# resource "aws_lambda_permission" "s3" {
#   count = var.resource == "s3" ? 1 : 0
#   statement_id  = "AllowS3Invoke"
#   action        = "lambda:InvokeFunction"
#   function_name = format("arn:aws:lambda:us-east-1:%s:function:%s", var.account_id, var.lambda_name)
#   principal     = "s3.amazonaws.com"
#   source_arn    = format("arn:aws:s3:::%s",var.bucket_name)
# }
