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

resource "aws_s3_bucket_public_access_block" "s3" {
  bucket = aws_s3_bucket.codepipeline_app.id

  block_public_acls       = try(var.bucket_public_access_block.block_public_acls, true)
  block_public_policy     = try(var.bucket_public_access_block.block_public_policy, true)
  ignore_public_acls      = try(var.bucket_public_access_block.ignore_public_acls, true)
  restrict_public_buckets = try(var.bucket_public_access_block.restrict_public_buckets, true)
}

resource "aws_s3_bucket_policy" "s3" {
  bucket = aws_s3_bucket.codepipeline_app.id
  
  policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": ${jsonencode(var.bucket_policy.Statement)}
}
POLICY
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
      name             = "TaskDefinitionUpdate"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      input_artifacts  = ["SourceArtifact"]
      output_artifacts = ["TaskDefinition"]
      version          = "1"

      configuration = {
        "ProjectName" = var.deploy_app
      }
    }
  }

  stage {
    name = "Deploy"

      dynamic "action" {
          for_each = var.approval ? [var.approval] : []
          content {
          name      = "Approve"
          category  = "Approval"
          owner     = "AWS"
          provider  = "Manual"
          run_order = 1
          version   = "1"
        }
      }
    action {
      name            = "Deploy"
      category        = "Deploy"
      owner           = "AWS"
      provider        = "CodeDeployToECS"
      input_artifacts = ["TaskDefinition"]
      run_order       = 2
      version         = "1"

      configuration = {
        ApplicationName                = var.deploy_app
        DeploymentGroupName            = var.deploy_app
        TaskDefinitionTemplateArtifact = "TaskDefinition"
        AppSpecTemplateArtifact        = "TaskDefinition"
        TaskDefinitionTemplatePath     = var.taskdef_file
        AppSpecTemplatePath            = var.appspec_file
      }
    }
  }
}
