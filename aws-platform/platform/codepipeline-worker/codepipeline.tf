resource "aws_s3_bucket" "codepipeline_worker" {
  bucket_prefix = "codepipeline-worker-"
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

resource "aws_iam_role" "codepipeline_worker_role" {
  name_prefix = "codepipeline-worker-"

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

resource "aws_iam_role_policy" "codepipeline_worker_policy" {
  name_prefix = "codepipeline-worker-"
  role        = aws_iam_role.codepipeline_worker_role.id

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
        "${aws_s3_bucket.codepipeline_worker.arn}",
        "${aws_s3_bucket.codepipeline_worker.arn}/*"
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
        "ecs:*"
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

resource "aws_codepipeline" "codepipeline_worker" {
  name     = var.deploy_worker
  role_arn = aws_iam_role.codepipeline_worker_role.arn

  artifact_store {
    location = aws_s3_bucket.codepipeline_worker.bucket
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
        BranchName           = "master"
        ConnectionArn        = var.connection_arn != "" ? var.connection_arn : null
        FullRepositoryId     = var.connection_arn != "" ? "${var.connection_org_name}/${var.codecommit_repo}" : null
        OutputArtifactFormat = var.connection_arn != "" ? "CODEBUILD_CLONE_REF" : null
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
        "ProjectName" = var.deploy_worker
      }
    }
  }

  stage {
    name = "Deploy"

    action {
      name      = "Approve"
      category  = "Approval"
      owner     = "AWS"
      provider  = "Manual"
      run_order = 1
      version   = "1"
    }

    action {
      name            = "Deploy"
      category        = "Deploy"
      owner           = "AWS"
      provider        = "ECS"
      input_artifacts = ["TaskDefinition"]
      run_order       = 2
      version         = "1"

      configuration = {
        ClusterName = var.cluster_name
        ServiceName = var.service_name
        FileName    = var.imagedef_file
      }
    }
  }
}
