resource "aws_cloudwatch_event_rule" "ecr" {
  count       = var.connection_arn == "" && var.ecr_repo != "" ? 1 : 0
  name_prefix = "ecr-${var.ecr_repo}-"

  description = "Triggers codepipeline for pushes on ${var.ecr_repo} ECR pipeline"

  event_pattern = <<EOF
{
  "source": [
    "aws.ecr"
  ],
  "detail-type": [
    "ECR Image Action"
  ],
  "detail": {
    "action-type": [
      "PUSH"
    ],
    "result": [
      "SUCCESS"
    ],
    "repository-name": [
      "${var.ecr_repo}"
    ]
  }
}
EOF
}

resource "aws_cloudwatch_event_target" "ecr" {
  count    = var.connection_arn == "" && var.ecr_repo != "" ? 1 : 0
  rule     = aws_cloudwatch_event_rule.ecr[0].name
  arn      = aws_codepipeline.codepipeline_app.arn
  role_arn = aws_iam_role.codepipeline_app_event[0].arn
}
