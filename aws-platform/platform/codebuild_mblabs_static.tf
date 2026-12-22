resource "aws_codebuild_project" "build_static_app" {
  for_each = { for build in local.workspace.mblabs.static_builds : build.name => build }
  name          = "${each.value.ecr_name}-build"
  description   = "codebuild_project"
  build_timeout = "40"
  service_role  = aws_iam_role.codebuild_role[0].arn

  artifacts {
    type = "NO_ARTIFACTS"
  }

  environment {
    compute_type                = "BUILD_GENERAL1_MEDIUM"
    image                       = try(each.value.image_environment, "aws/codebuild/amazonlinux2-x86_64-standard:2.0")
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = try(each.value.image_pull_credentials_type_build, "CODEBUILD")
    privileged_mode             = true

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
      for_each =  try(each.value.environment, [])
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



resource "aws_codebuild_project" "deploy_static_app" {
  for_each = { for build in local.workspace.mblabs.static_builds : build.name => build }
  name          = "deploy-${each.value.ecr_name}"
  description   = "codebuild_project"
  build_timeout = "40"
  service_role  = "arn:aws:iam::839318532592:role/InfraDeployCodebuild"

  artifacts {
    type = "NO_ARTIFACTS"
  }

  environment {
    compute_type                = "BUILD_GENERAL1_MEDIUM"
    image                       = try(each.value.build_image ,"public.ecr.aws/dnxbrasil/oni:2.5.4")
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = try(each.value.image_pull_credentials_type_deploy ,"CODEBUILD")
    privileged_mode             = true



    environment_variable {
      name  = "NODE_ENV"
      value = each.value.node_env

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
    location        = each.value.production ? local.workspace.mblabs.deploy.production.location : each.value.node_env == "homolog" ? local.workspace.mblabs.deploy.homolog.location : local.workspace.mblabs.deploy.development.location #"https://github.com/mitchellh/packer.git"
    git_clone_depth = 1

    git_submodules_config {
      fetch_submodules = true
    }
  }

  source_version = each.value.production ? local.workspace.mblabs.deploy.production.source_version : local.workspace.mblabs.deploy.homolog.source_version  #"master"

  vpc_config {
    vpc_id = module.network[0].vpc_id

    subnets = module.network[0].private_subnet_ids

    security_group_ids = [aws_security_group.mblabs_build_sg[0].id]
  }

  tags = {
    Environment = "Static"
  }
}


