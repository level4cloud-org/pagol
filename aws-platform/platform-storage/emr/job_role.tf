data "aws_iam_policy_document" "assume_role_emr" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["elasticmapreduce.amazonaws.com", "application-autoscaling.amazonaws.com", "ops.emr-serverless.amazonaws.com", "emr-serverless.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "emr_job_role" {
   name_prefix        = var.name
   assume_role_policy = data.aws_iam_policy_document.assume_role_emr.json

}

resource "aws_iam_policy" "emr" {
    count = var.policy != "" ? 1 : 0
    name_prefix = var.name 
    policy = jsonencode({
    Version = "2012-10-17"
    Statement = var.policy
  })
}
  #   Statement = [
  #     {
  #       Action = var.emr_policy.actions#["s3:GetObject", "s3:ListBucket"]
  #       Effect   = var.emr_policy.effect #"Allow"
  #       Resource = ["arn:aws:s3:::*.elasticmapreduce",
  #               "arn:aws:s3:::*.elasticmapreduce/*"]
  #     },
  #     {
  #       Action = [
  #               "s3:PutObject",
  #               "s3:GetObject",
  #               "s3:ListBucket",
  #               "s3:DeleteObject"
  #       ]
  #       Effect   = "Allow"
  #       Resource = ["arn:aws:s3:::loyalty-miles-yield-input-hml/*", "arn:aws:s3:::loyalty-miles-yield-input-hml",
  #                "arn:aws:s3:::loyalty-miles-yield-output-hml/*", "arn:aws:s3:::loyalty-miles-yield-output-hml"]
  #     },
  #     {
  #       Action = [
  #               "dynamodb:*"
  #       ]
  #       Effect   = "Allow"
  #       Resource = ["arn:aws:dynamodb:us-east-1:136587780966:table/pagol_miles_yield_exception_days_table",
  #                   "arn:aws:dynamodb:us-east-1:136587780966:table/pagol_miles_yield_journey_table",
  #                   "arn:aws:dynamodb:us-east-1:136587780966:table/pagol_miles_yield_rules_table"]
  #     }          
  #   ]
  # })


resource "aws_iam_role_policy_attachment" "emr_kms_s3" {
  count      = var.policy != "" ? 1 : 0
  role       = aws_iam_role.emr_job_role.name
  policy_arn = aws_iam_policy.emr[0].arn
}