resource "aws_codecommit_repository" "repo" {
  count           = var.connection_arn == "" ? length(var.repositories) : 0
  repository_name = var.repositories[count.index].name
  description     = var.repositories[count.index].name
}

resource "aws_iam_role" "codepipeline_event" {
  count       = var.connection_arn == "" ? 1 : 0
  name_prefix = "codepipeline-event-"

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "events.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy" "codepipeline_event" {
  count       = var.connection_arn == "" ? 1 : 0
  name_prefix = "codepipeline-"
  role        = aws_iam_role.codepipeline_event[0].id

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect":"Allow",
      "Action": [
        "codepipeline:StartPipelineExecution"
      ],
      "Resource": ["*"]
    }
  ]
}
EOF
}

resource "aws_cloudwatch_event_rule" "codecommit" {
  count       = var.connection_arn == "" ? length(var.repositories) : 0
  name_prefix = "${var.repositories[count.index].name}-"

  description = "Triggers codepipeline for pushes on ${var.repositories[count.index].name}"

  event_pattern = <<EOF
{
  "source": [
    "aws.codecommit"
  ],
  "detail-type": [
    "CodeCommit Repository State Change"
  ],
  "resources": [
    "${aws_codecommit_repository.repo[count.index].arn}"
  ],
  "detail": {
    "event": [
      "referenceCreated",
      "referenceUpdated"
    ],
    "referenceType": [
      "branch"
    ],
    "referenceName": [
      "master"
    ]
  }
}
EOF
}

resource "aws_cloudwatch_event_target" "codecommit" {
  count    = var.connection_arn == "" ? length(var.repositories) : 0
  rule     = aws_cloudwatch_event_rule.codecommit[count.index].name
  arn      = aws_codepipeline.codepipeline[count.index].arn
  role_arn = aws_iam_role.codepipeline_event[0].arn
}
