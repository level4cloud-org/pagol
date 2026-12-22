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
        "${aws_s3_bucket.codepipeline_app.arn}/*",
        "${aws_s3_bucket.codepipeline_app.arn}"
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
      "Resource": [
        "*"
      ],
      "Action": [
         "ec2:DescribeSecurityGroups",
         "ec2:DescribeSecurityGroupRules",
        "ec2:CreateNetworkInterface",
        "ec2:DescribeDhcpOptions",
        "ec2:DescribeNetworkInterfaces",
        "ec2:CreateNetworkInterfacePermission",
        "ec2:DeleteNetworkInterface",
        "ec2:DescribeSubnets",
        "ec2:DescribeVpcs"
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
    },    
    {
      "Effect": "Allow",
      "Action": [
          "ecr:GetAuthorizationToken",
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetDownloadUrlForLayer",
          "ecr:GetRepositoryPolicy",
          "ecr:DescribeRepositories",
          "ecr:CompleteLayerUpload",
          "ecr:InitiateLayerUpload",
          "ecr:PutImage",
          "ecr:UploadLayerPart",
          "ecr:ListImages",
          "ecr:DescribeImages",
          "ecr:BatchGetImage",
          "ecr:GetLifecyclePolicy",
          "ecr:GetLifecyclePolicyPreview",
          "ecr:ListTagsForResource",
          "ecr:DescribeImageScanFindings"
      ],
      "Resource": "*"
    },{
      "Effect": "Allow",
      "Action": "codepipeline:ListPipelineExecutions",
      "Resource": "*"
    }
  ]
}
EOF
}

resource "aws_codebuild_project" "runner" {
  name          = var.deploy_app
  description   = var.deploy_app
  build_timeout = "60"
  service_role  = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${aws_iam_role.codebuild_role.name}"

  artifacts {
    encryption_disabled    = true
    name                   = var.codecommit_repo
    override_artifact_name = false
    type                   = "S3"
    location               = aws_s3_bucket.codepipeline_app.id
  }

  dynamic "vpc_config" {
  for_each = var.enable_vpc == true ? [1] : []
    content{
    vpc_id = var.vpc_id

    subnets = var.subnet_ids

    security_group_ids = var.security_group_ids
    }
  }


  
  #TODO Transformar isso em Dynamic
  environment {
    compute_type                = "BUILD_GENERAL1_MEDIUM"
    image                       = "aws/codebuild/amazonlinux2-x86_64-standard:3.0"
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = "CODEBUILD"
    privileged_mode             = true
    environment_variable {
      name  = "AWS_DEFAULT_REGION"
      type  = "PLAINTEXT" 
      value = "us-east-1"
      }
    environment_variable {
      name  = "AWS_ACCOUNT_ID"
      type  = "PLAINTEXT"
      value = "136587780966"
      }
    environment_variable {
      name  = "IMAGE_REPO_NAME"
      type  = "PLAINTEXT"
      value = var.ecr_repo      
      }
  }

  logs_config {
    cloudwatch_logs {
      group_name = aws_cloudwatch_log_group.codebuild_logs.name
    }
  }

  source {
    buildspec       = try(var.buildspec_file, "buildspec.yml")
    type            = var.connection_arn == "" ? "CODECOMMIT" : try(var.connection_source_type, "NO_SOURCE")
    location        = try(aws_codecommit_repository.repo[0].clone_url_http, var.connection_location)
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
