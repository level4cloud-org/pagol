resource "aws_cloudwatch_log_group" "codebuild_logs" {
  name = "/codebuild/${var.codecommit_repo}"
}

resource "aws_iam_role" "codebuild_role" {
  name_prefix = "codebuild-"

  assume_role_policy = <<-EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "codebuild.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}  
EOF
}

resource "aws_iam_role_policy" "codebuild" {
  name_prefix = "codebuild-"
  role        = aws_iam_role.codebuild_role.id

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
        "${aws_s3_bucket.codepipeline_worker.arn}/*",
        "${aws_s3_bucket.codepipeline_worker.arn}"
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
          "ecr:GetAuthorizationToken",
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetDownloadUrlForLayer",
          "ecr:GetRepositoryPolicy",
          "ecr:DescribeRepositories",
          "ecr:ListImages",
          "ecr:DescribeImages",
          "ecr:BatchGetImage",
          "ecr:GetLifecyclePolicy",
          "ecr:GetLifecyclePolicyPreview",
          "ecr:ListTagsForResource",
          "ecr:DescribeImageScanFindings"
      ],
      "Resource": "*"
    }
  ]
}
EOF
}

resource "aws_codebuild_project" "runner" {
  name          = var.deploy_worker
  description   = var.deploy_worker
  build_timeout = "60"
  service_role  = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${aws_iam_role.codebuild_role.name}"

  artifacts {
    encryption_disabled    = true
    name                   = var.codecommit_repo
    override_artifact_name = false
    type                   = "S3"
    location               = aws_s3_bucket.codepipeline_worker.id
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
      group_name = aws_cloudwatch_log_group.codebuild_logs.name
    }
  }

  source {
    buildspec       = try(var.buildspec_file, "buildspec.yml")
    type            = var.connection_arn == "" ? "CODECOMMIT" : "NO_SOURCE"
    location        = try(aws_codecommit_repository.repo[0].clone_url_http, null)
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
