resource "aws_lambda_permission" "eventbridge" {
  count = var.resource == "eventbridge" ? 1 : 0
  statement_id  = "AllowExecutionFromCloudWatch"
  action        = "lambda:InvokeFunction"
  function_name = format("arn:aws:lambda:%s:%s:function:%s", var.region, var.account_id, var.lambda_name)
  principal     = "events.amazonaws.com"
  source_arn    = format("arn:aws:events:%s:%s:rule/%s", var.region, var.account_id, var.rule_name)
  # qualifier     = aws_lambda_alias.alias[0].name
}

# resource "aws_lambda_alias" "alias" {
#   count = var.resource == "eventbridge" ? 1 : 0
#   name             = var.lambda_name
#   function_name    = var.lambda_name
#   function_version = "$LATEST"
# }