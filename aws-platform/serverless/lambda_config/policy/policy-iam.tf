resource "aws_lambda_permission" "url" {
  count         = var.action == "InvokeFunctionUrl" ? 1 : 0
  statement_id  = "AllowExecutionFromAnotherAccount"
  action        = "lambda:InvokeFunctionUrl"
  function_name = format("arn:aws:lambda:%s:%s:function:%s", var.region, var.account_id, var.lambda_name)
  principal     = var.principal
  
  # source_account = var.source_account
  function_url_auth_type = "AWS_IAM"

  # Adds the following condition keys
  # "Condition": {
  #      "StringEquals": {
  #        "AWS:SourceAccount": "444455556666",
  #        "lambda:FunctionUrlAuthType": "AWS_IAM"
  #      }
  #    }

}
