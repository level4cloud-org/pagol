resource "aws_s3_bucket" "codepipeline_app" {
  bucket_prefix = "codepipeline-app-"
  acl           = "private"
    server_side_encryption_configuration {
    rule {
      bucket_key_enabled = true
      apply_server_side_encryption_by_default {
        kms_master_key_id = var.kms_key.arn
        sse_algorithm = "aws:kms"
      }
    }
  }
}

resource "aws_iam_role" "codepipeline_app_role" {
  name_prefix = "codepipeline-app-"

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "codepipeline.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy" "codepipeline_app_policy" {
  name_prefix = "codepipeline-app-"
  role        = aws_iam_role.codepipeline_app_role.id

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect":"Allow",
      "Action": [
        "s3:GetObject",
        "s3:GetObjectVersion",
        "s3:GetBucketVersioning",
        "s3:PutObject"
      ],
      "Resource": [
        "${aws_s3_bucket.codepipeline_app.arn}",
        "${aws_s3_bucket.codepipeline_app.arn}/*"
      ]
    },
    {
      "Action": [
        "codestar-connections:UseConnection"
      ],
      "Effect": "Allow",
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "codebuild:BatchGetBuilds",
        "codebuild:StartBuild"
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
          "codecommit:CancelUploadArchive",
          "codecommit:GetBranch",
          "codecommit:GetCommit",
          "codecommit:GetUploadArchiveStatus",
          "codecommit:UploadArchive"
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "codedeploy:CreateDeployment",
        "codedeploy:GetApplication",
        "codedeploy:GetApplicationRevision",
        "codedeploy:GetDeployment",
        "codedeploy:GetDeploymentConfig",
        "codedeploy:RegisterApplicationRevision"
      ],
      "Resource": "*"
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
        "ecs:*"
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "iam:PassRole"
      ],
      "Resource": "*",
      "Condition": {
        "StringLike": {
          "iam:PassedToService": [
              "ecs-tasks.amazonaws.com"
          ]
        }
      } 
    }
  ]
}
EOF
}

resource "aws_codepipeline" "codepipeline_app" {
  name     = var.deploy_app
  role_arn = aws_iam_role.codepipeline_app_role.arn

  artifact_store {
    location = aws_s3_bucket.codepipeline_app.bucket
    type     = "S3"
  }

  stage {
    name = "Source"

    action {
      name             = "Source"
      category         = "Source"
      owner            = "AWS"
      provider         = var.connection_arn != "" ? "CodeStarSourceConnection" : "CodeCommit"
      output_artifacts = ["SourceArtifact"]
      version          = "1"

      configuration = {
        BranchName           = try(var.branch_name, "master")
        ConnectionArn        = var.connection_arn != "" ? var.connection_arn : null
        FullRepositoryId     = var.connection_arn != "" ? "${var.connection_org_name}/${var.codecommit_repo}" : null
        OutputArtifactFormat = var.connection_arn != "" ? null : null #CODE_BUILD_CLONE_REF??
        PollForSourceChanges = var.connection_arn != "" ? null : "false"
        RepositoryName       = var.connection_arn != "" ? null : aws_codecommit_repository.repo[0].repository_name
      }
    }
  }

  stage {
    name = "Build"

    action {
      name             = "BuildLib"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      input_artifacts  = ["SourceArtifact"]
      output_artifacts = ["Lib"]
      version          = "1"

      configuration = {
        "ProjectName" = var.deploy_app
      }
    }
  }
}
