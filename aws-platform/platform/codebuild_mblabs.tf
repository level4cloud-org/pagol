
resource "aws_codecommit_repository" "devops-homolog" {
  count = local.workspace.mblabs.enabled ?  1 : 0
  repository_name = local.workspace.mblabs.repository_name
  description     = "DevOps repo"
}

resource "aws_codecommit_repository" "devops-production" {
  count = local.workspace.mblabs.enabled ?  1 : 0
  repository_name = local.workspace.mblabs.production_repository_name
  description     = "DevOps Production repo"
}

resource "aws_codecommit_repository" "devops-development" {
  count = local.workspace.mblabs.enabled ?  1 : 0
  repository_name = local.workspace.mblabs.development_repository_name
  description     = "DevOps Development repo"
}


resource "aws_s3_bucket" "codepipeline_artifacts" {
  count = local.workspace.mblabs.enabled ?  1 : 0
  bucket = "mblabs-codepipeline-artifacts"
}

resource "aws_s3_bucket_acl" "codepipeline_artifacts_acl" {
  count = local.workspace.mblabs.enabled ?  1 : 0
  bucket = aws_s3_bucket.codepipeline_artifacts[0].id
  acl    = "private"
}



resource "aws_s3_bucket" "build_cache" {
  count = local.workspace.mblabs.enabled ?  1 : 0
  bucket = "mblabs-build-cache"
}

resource "aws_s3_bucket_acl" "build_cache_acl" {
  count = local.workspace.mblabs.enabled ?  1 : 0
  bucket = aws_s3_bucket.build_cache[0].id
  acl    = "private"
}

resource "aws_iam_role" "codebuild_role" {
  count = local.workspace.mblabs.enabled ?  1 : 0
  name = "codebuild_role"

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": ["codebuild.amazonaws.com", "codepipeline.amazonaws.com"]
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy" "codebuild_policy" {
  count = local.workspace.mblabs.enabled ?  1 : 0
  role = aws_iam_role.codebuild_role[0].name

  policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": [
    {
        "Effect": "Allow",
        "Resource": [
            "arn:aws:secretsmanager:us-east-1:${local.workspace.aws_account_id}:secret:hml/codebuild/*"
        ],
        "Action": [
            "secretsmanager:GetSecretValue"
        ]
    },
    {
      "Effect" : "Allow",
      "Action" : [
        "codecommit:*"
      ],
      "Resource" : [
        "arn:aws:codecommit:us-east-1:839318532592:devops",
        "arn:aws:codecommit:us-east-1:839318532592:devops*",
        "arn:aws:codecommit:us-east-1:839318532592:devops-development"
      ]
    },
    
    {
      "Effect": "Allow",
      "Resource": [
        "arn:aws:logs:*:839318532592:log-group:/aws/codebuild/*",
        "arn:aws:logs:*:839318532592:log-group:/codebuild/*",
        "arn:aws:logs:*:839318532592:log-group:/build/*",
        "arn:aws:logs:*:839318532592:log-group:CODE-BUILD/*",
        "arn:aws:logs:*:839318532592:log-group:/CODE-BUILD/*"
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
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "ec2:CreateNetworkInterfacePermission"
      ],
      "Resource": [
        "arn:aws:ec2:us-east-1:123456789012:network-interface/*"
      ]
      },
    {
      "Effect": "Allow",
      "Action": [
        "s3:*"
      ],
      "Resource": [
        "${aws_s3_bucket.build_cache[0].arn}",
        "${aws_s3_bucket.build_cache[0].arn}/*"
      ]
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
},
{
    "Effect": "Allow",
    "Action": "codepipeline:ListPipelineExecutions",
    "Resource": "*"
}
  ]
}
POLICY
}

resource "aws_security_group" "mblabs_build_sg" {
  count = local.workspace.mblabs.enabled ?  1 : 0

  name        = "allow outgoing traffic"
  description = "Allow Outfoing traffic"
  vpc_id      = module.network[0].vpc_id

  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

}


resource "aws_codebuild_project" "build_app" {
  for_each = { for build in local.workspace.mblabs.builds : build.name => build }
  name          = each.value.name
  description   = "codebuild_project"
  build_timeout = "40"
  service_role  = aws_iam_role.codebuild_role[0].arn

  artifacts {
    type = "NO_ARTIFACTS"
  }

  cache {
    type     = "S3"
    location = aws_s3_bucket.build_cache[0].bucket
  }

  environment {
    compute_type                = "BUILD_GENERAL1_MEDIUM"
    image                       = try(each.value.image_environment, "aws/codebuild/amazonlinux2-x86_64-standard:2.0")
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = try(each.value.image_pull_credentials_type, "CODEBUILD")
    privileged_mode             = true

    environment_variable {
      name  = "WL_ENV"
      value = "pagol"
    }

    environment_variable {
      name  = "REPOSITORY_URI"
      value = "839318532592.dkr.ecr.us-east-1.amazonaws.com/${each.value.ecr_name}"
    }
    environment_variable {
      name  = "AWS_ACCOUNT_ID"
      value = local.workspace.aws_account_id
    }
    environment_variable {
      name  = "AWS_DEFAULT_REGION"
      value = local.workspace.aws_region
    }

    dynamic "environment_variable" {
      for_each =  try(each.value.environment_variables, [])
      content {
        name = environment_variable.value.name
        value = environment_variable.value.value
        type = environment_variable.value.type
      }
    }

  }

  logs_config {
    cloudwatch_logs {
      group_name  = "/codebuild/app"
      stream_name = "${each.value.name}"
    }

    s3_logs {
      status   = "ENABLED"
      location = "${aws_s3_bucket.build_cache[0].id}/build-log"
    }
  }
  source {
    buildspec       = try(each.value.buildspec_file, "buildspec.yml")
    type            = each.value.git #"GITHUB"
    location        = each.value.location #"https://github.com/mitchellh/packer.git"
    git_clone_depth = 1

    git_submodules_config {
      fetch_submodules = true
    }
  }

  source_version = each.value.source_version #"master"

  vpc_config {
    vpc_id = module.network[0].vpc_id

    subnets = module.network[0].private_subnet_ids

    security_group_ids = [aws_security_group.mblabs_build_sg[0].id]
  }

  tags = {
    Environment = "Prod"
  }
}



resource "aws_codebuild_project" "deploy_app" {
  for_each = { for build in local.workspace.mblabs.builds : build.name => build }
  name          = "deploy-${each.value.ecr_name}-homolog"
  description   = "codebuild_project"
  build_timeout = "40"
  service_role  = "arn:aws:iam::839318532592:role/InfraDeployCodebuild"

  artifacts {
    type = "NO_ARTIFACTS"
  }

  environment {
    compute_type                = "BUILD_GENERAL1_MEDIUM"
    image                       = try(each.value.image_build ,"public.ecr.aws/dnxbrasil/oni:3.1.2")
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = try(each.value.image_pull_credentials_type ,"SERVICE_ROLE")
    privileged_mode             = true



    environment_variable {
      name  = "NODE_ENV"
      value = local.workspace.mblabs.deploy.homolog.node_env

    }
    environment_variable {
      name  = "ECR_REPO"
      value = each.value.ecr_name
    }

    environment_variable {
      name  = "REGION"
      value = local.workspace.aws_region
    }

    environment_variable {
      name  = "IS_IT_WORKER"
      value = try(each.value.worker, false) ? "-w" : "" 
    }

    environment_variable {
      name  = "XRAY_ENABLED"
      value = try(each.value.xray, false) ? "-x" : "" 
    }

  }

  logs_config {
    cloudwatch_logs {
      group_name  = "/codebuild/deploy"
      stream_name = "${each.value.name}"
    }

    s3_logs {
      status   = "ENABLED"
      location = "${aws_s3_bucket.build_cache[0].id}/build-log"
    }
  }
  source {
    buildspec       = try(local.workspace.mblabs.deploy.homolog.buildspec_file, "buildspec.yml")
    type            = local.workspace.mblabs.deploy.homolog.git #"CODECOMMIT" "GITHUB"
    location        = local.workspace.mblabs.deploy.homolog.location #"https://github.com/mitchellh/packer.git"
    git_clone_depth = 1

    git_submodules_config {
      fetch_submodules = true
    }
  }

  source_version = local.workspace.mblabs.deploy.homolog.source_version #"master"

  vpc_config {
    vpc_id = module.network[0].vpc_id

    subnets = module.network[0].private_subnet_ids

    security_group_ids = [aws_security_group.mblabs_build_sg[0].id]
  }

  tags = {
    Environment = "HML"
  }
}



resource "aws_codebuild_project" "deploy_app_production" {
  for_each = { for build in local.workspace.mblabs.builds : build.name => build }
  name          = "deploy-${each.value.ecr_name}-production"
  description   = "codebuild_project"
  build_timeout = "40"
  service_role  = "arn:aws:iam::839318532592:role/InfraDeployCodebuild"

  artifacts {
    type = "NO_ARTIFACTS"
  }

  environment {
    compute_type                = "BUILD_GENERAL1_MEDIUM"
    image                       = try(each.value.image_build_prod ,"public.ecr.aws/dnxbrasil/oni:3.1.2")
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = try(each.value.image_pull_credentials_type_prod ,"SERVICE_ROLE")
    privileged_mode             = true



    environment_variable {
      name  = "NODE_ENV"
      value = local.workspace.mblabs.deploy.production.node_env

    }
    environment_variable {
      name  = "ECR_REPO"
      value = each.value.ecr_name
    }

    environment_variable {
      name  = "REGION"
      value = local.workspace.aws_region
    }

    environment_variable {
      name  = "IS_IT_WORKER"
      value = try(each.value.worker, false) ? "-w" : "" 
    }
    environment_variable {
      name  = "XRAY_ENABLED"
      value = try(each.value.xray, false) ? "-x" : "" 
    }
  }

  logs_config {
    cloudwatch_logs {
      group_name  = "/codebuild/production/deploy"
      stream_name = "${each.value.name}"
    }

    s3_logs {
      status   = "ENABLED"
      location = "${aws_s3_bucket.build_cache[0].id}/build-log"
    }
  }
  source {
    buildspec       = try(local.workspace.mblabs.deploy.production.buildspec_file, "buildspec.yml")
    type            = local.workspace.mblabs.deploy.production.git #"CODECOMMIT" "GITHUB"
    location        = local.workspace.mblabs.deploy.production.location #"https://github.com/mitchellh/packer.git"
    git_clone_depth = 1

    git_submodules_config {
      fetch_submodules = true
    }
  }

  source_version = local.workspace.mblabs.deploy.production.source_version #"master"

  vpc_config {
    vpc_id = module.network[0].vpc_id

    subnets = module.network[0].private_subnet_ids

    security_group_ids = [aws_security_group.mblabs_build_sg[0].id]
  }

  tags = {
    Environment = "Prod"
  }
}




resource "aws_codebuild_project" "deploy_app_development" {
  for_each = { for build in local.workspace.mblabs.builds : build.name => build }
  name          = "deploy-${each.value.ecr_name}-development"
  description   = "codebuild_project"
  build_timeout = "40"
  service_role  = "arn:aws:iam::839318532592:role/InfraDeployCodebuild"

  artifacts {
    type = "NO_ARTIFACTS"
  }

  environment {
    compute_type                = "BUILD_GENERAL1_MEDIUM"
    image                       = try(each.value.image_build_dev ,"public.ecr.aws/dnxbrasil/oni:3.1.2")
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = try(each.value.image_pull_credentials_type_dev ,"SERVICE_ROLE")
    privileged_mode             = true



    environment_variable {
      name  = "NODE_ENV"
      value = local.workspace.mblabs.deploy.development.node_env

    }
    environment_variable {
      name  = "ECR_REPO"
      value = each.value.ecr_name
    }

    environment_variable {
      name  = "REGION"
      value = local.workspace.aws_region
    }

    environment_variable {
      name  = "IS_IT_WORKER"
      value = try(each.value.worker, false) ? "-w" : "" 
    }

    environment_variable {
      name  = "XRAY_ENABLED"
      value = try(each.value.xray, false) ? "-x" : "" 
    }

  }

  logs_config {
    cloudwatch_logs {
      group_name  = "/codebuild/deploy"
      stream_name = "${each.value.name}"
    }

    s3_logs {
      status   = "ENABLED"
      location = "${aws_s3_bucket.build_cache[0].id}/build-log"
    }
  }
  source {
    buildspec       = try(local.workspace.mblabs.deploy.development.buildspec_file, "buildspec.yml")
    type            = local.workspace.mblabs.deploy.development.git #"CODECOMMIT" "GITHUB"
    location        = local.workspace.mblabs.deploy.development.location #"https://github.com/mitchellh/packer.git"
    git_clone_depth = 1

    git_submodules_config {
      fetch_submodules = true
    }
  }

  source_version = local.workspace.mblabs.deploy.development.source_version #"master"

  vpc_config {
    vpc_id = module.network[0].vpc_id

    subnets = module.network[0].private_subnet_ids

    security_group_ids = [aws_security_group.mblabs_build_sg[0].id]
  }

  tags = {
    Environment = "Dev"
  }
}