resource "aws_codecommit_repository" "repo" {
  count           = var.connection_arn == "" ? 1 : 0
  repository_name = var.codecommit_repo
  description     = var.codecommit_repo
}

resource "aws_iam_role" "codepipeline_worker_event" {
  count       = var.connection_arn == "" ? 1 : 0
  name_prefix = "codepipeline-worker-event-"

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

resource "aws_iam_role_policy" "codepipeline_worker_event" {
  count       = var.connection_arn == "" ? 1 : 0
  name_prefix = "codepipeline-worker-"
  role        = aws_iam_role.codepipeline_worker_event[0].id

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
  count       = var.connection_arn == "" ? 1 : 0
  name_prefix = "${var.codecommit_repo}-"

  description = "Triggers codepipeline for pushes on ${var.codecommit_repo}"

  event_pattern = <<EOF
{
  "source": [
    "aws.codecommit"
  ],
  "detail-type": [
    "CodeCommit Repository State Change"
  ],
  "resources": [
    "${aws_codecommit_repository.repo[0].arn}"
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
  count    = var.connection_arn == "" ? 1 : 0
  rule     = aws_cloudwatch_event_rule.codecommit[0].name
  arn      = aws_codepipeline.codepipeline_worker.arn
  role_arn = aws_iam_role.codepipeline_worker_event[0].arn
}
