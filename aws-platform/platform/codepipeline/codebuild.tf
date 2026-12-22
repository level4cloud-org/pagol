resource "aws_cloudwatch_log_group" "codebuild_logs" {
  count = length(var.repositories)
  name  = "/codebuild/${var.repositories[count.index].name}"
}

resource "aws_iam_role_policy" "codebuild" {
  name_prefix = "codebuild-"
  role        = local.codebuild_iam_role_name

  policy = <<-EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Resource": [
        "arn:aws:logs:*:${data.aws_caller_identity.current.account_id}:log-group:/aws/codebuild/*:*",
        "arn:aws:logs:*:${data.aws_caller_identity.current.account_id}:log-group:/aws/codebuild/*",
        "arn:aws:logs:*:${data.aws_caller_identity.current.account_id}:log-group:/codebuild/*"
      ],
      "Action": [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ]
    },
    {
      "Effect": "Allow",
      "Resource": [
        "*"
      ],
      "Action": [
        "codestar-connections:UseConnection"
      ]
    },
    {
      "Effect": "Allow",
      "Resource": [
        "${aws_s3_bucket.codepipeline.arn}/*",
        "${aws_s3_bucket.codepipeline.arn}"
      ],
      "Action": [
        "s3:PutObject",
        "s3:GetObject",
        "s3:GetObjectVersion",
        "s3:GetBucketAcl",
        "s3:GetBucketLocation"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "codebuild:CreateReportGroup",
        "codebuild:CreateReport",
        "codebuild:UpdateReport",
        "codebuild:BatchPutTestCases",
        "codebuild:BatchPutCodeCoverages"
      ],
      "Resource": ["*"]
    },
    {
      "Effect": "Allow",
      "Action": [
        "kms:Decrypt",
        "kms:Encrypt",
        "kms:GenerateDataKey"
      ],
      "Resource": ["${var.kms_key.arn}"]
    }     
  ]
}
EOF
}

resource "aws_codebuild_project" "runner" {
  count         = length(var.repositories)
  name          = var.repositories[count.index].name
  description   = var.repositories[count.index].name
  build_timeout = "60"
  service_role  = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${local.codebuild_iam_role_name}"

  artifacts {
    encryption_disabled    = true
    name                   = var.repositories[count.index].name
    override_artifact_name = false
    type                   = "S3"
    location               = aws_s3_bucket.codepipeline.id
  }

  environment {
    compute_type                = "BUILD_GENERAL1_MEDIUM"
    image                       = "aws/codebuild/amazonlinux2-x86_64-standard:3.0"
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = "CODEBUILD"
    privileged_mode             = true
  }

  logs_config {
    cloudwatch_logs {
      group_name = aws_cloudwatch_log_group.codebuild_logs[count.index].name
    }
  }

  source {
    buildspec       = <<EOT
version: 0.2
phases:
  build:
    commands:
      - sh -c 'if [[ "$MODE" = "plan" ]]; then make init plan; fi '
      - sh -c 'if [[ "$MODE" = "apply" ]]; then make init apply; fi'
artifacts:
  files:
    - '**/*'
  name: $WORKSPACE
EOT
    type            = var.connection_arn == "" ? "CODECOMMIT" : "NO_SOURCE"
    location        = try(aws_codecommit_repository.repo[count.index].clone_url_http, null)
    git_clone_depth = var.connection_arn == "" ? 1 : 0

    dynamic "git_submodules_config" {
      for_each = var.connection_arn == "" ? [1] : []
      content {
        fetch_submodules = false
      }
    }
  }

  source_version = "refs/heads/master"
}
