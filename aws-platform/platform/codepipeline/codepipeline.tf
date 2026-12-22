resource "aws_s3_bucket" "codepipeline" {
  bucket_prefix = "codepipeline-"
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
  bucket = aws_s3_bucket.codepipeline.id

  block_public_acls       = try(var.bucket_public_access_block.block_public_acls, true)
  block_public_policy     = try(var.bucket_public_access_block.block_public_policy, true)
  ignore_public_acls      = try(var.bucket_public_access_block.ignore_public_acls, true)
  restrict_public_buckets = try(var.bucket_public_access_block.restrict_public_buckets, true)
}

resource "aws_s3_bucket_policy" "s3" {
  bucket = aws_s3_bucket.codepipeline.id
  
  policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": ${jsonencode(var.bucket_policy.Statement)}
}
POLICY
}


resource "aws_iam_role" "codepipeline_role" {
  name_prefix = "codepipeline-"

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

resource "aws_iam_role_policy" "codepipeline_policy" {
  name_prefix = "codepipeline-"
  role        = aws_iam_role.codepipeline_role.id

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
        "${aws_s3_bucket.codepipeline.arn}",
        "${aws_s3_bucket.codepipeline.arn}/*"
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

resource "aws_codepipeline" "codepipeline" {
  count    = length(var.repositories)
  name     = var.repositories[count.index].name
  role_arn = aws_iam_role.codepipeline_role.arn

  artifact_store {
    location = aws_s3_bucket.codepipeline.bucket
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
        FullRepositoryId     = var.connection_arn != "" ? "${var.connection_org_name}/${var.repositories[count.index].name}" : null
        OutputArtifactFormat = var.connection_arn != "" ? "CODEBUILD_CLONE_REF" : null
        PollForSourceChanges = var.connection_arn != "" ? null : "false"
        RepositoryName       = var.connection_arn != "" ? null : aws_codecommit_repository.repo[count.index].repository_name
      }
    }
  }

  dynamic "stage" {
    for_each = var.repositories[count.index].workspaces
    content {
      name = stage.value

      action {
        name             = "plan"
        category         = "Build"
        owner            = "AWS"
        provider         = "CodeBuild"
        input_artifacts  = ["SourceArtifact"]
        output_artifacts = [stage.value]
        run_order        = 1
        version          = "1"

        configuration = {
          "EnvironmentVariables" = jsonencode([{
            name  = "WORKSPACE"
            type  = "PLAINTEXT"
            value = stage.value
            },
            {
              name  = "MODE"
              type  = "PLAINTEXT"
              value = "plan"
          }])
          "ProjectName" = var.repositories[count.index].name
        }
      }

      action {
        name      = "approve"
        category  = "Approval"
        owner     = "AWS"
        provider  = "Manual"
        run_order = 2
        version   = "1"
      }

      action {
        name            = "apply"
        category        = "Build"
        owner           = "AWS"
        provider        = "CodeBuild"
        input_artifacts = [stage.value]
        run_order       = 3
        version         = "1"

        configuration = {
          "EnvironmentVariables" = jsonencode([{
            name  = "WORKSPACE"
            type  = "PLAINTEXT"
            value = stage.value
            },
            {
              name  = "MODE"
              type  = "PLAINTEXT"
              value = "apply"
          }])
          "ProjectName" = var.repositories[count.index].name
        }
      }
    }
  }
}
