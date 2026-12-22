module "codepipeline_apps" {
  source   = "./codepipeline-app"
  for_each = { for app in concat(local.workspace.ecs.apps, local.workspace.ecs.apps_v2) : app.name => app if try(app.codepipeline.enabled, false) }

  org_name        = local.workspace.org_name
  codecommit_repo = try(each.value.codecommit_repo, "")
  ecr_repo        = try(each.value.ecr_repo, "")
  deploy_app      = "${each.value.cluster_name}-${each.value.name}"
  buildspec_file  = try(each.value.buildspec_file, "buildspec.yml")
  appspec_file  = try(each.value.buildspec_file, "appspec.yaml")
  taskdef_file    = try(each.value.taskdef_file, "taskdef.json")
  connection_arn  = try(each.value.connection_arn, "")
  connection_source_type = try(each.value.connection_source_type, "")
  connection_location =  try(each.value.connection_location, "")
  branch_name =       try(each.value.branch_name, "master")
  approval    =       try(each.value.approval, true)
  connection_org_name =  try(each.value.connection_org_name, local.workspace.org_name)
  kms_key = aws_kms_key.codepipeline
  vpc_id = module.network[0].vpc_id
  subnet_ids = module.network[0].private_subnet_ids
  security_group_ids = [aws_security_group.allow_internal_alb[each.value.cluster_name].id]
  enable_vpc = try(each.value.enable_vpc, false)
  bucket_policy = try(each.value.codepipeline.bucket_policy, {})
  bucket_public_access_block = try(each.value.codepipeline.bucket_public_access_block, {})

}


module "codepipeline_apps_v2" {
  source   = "./codepipeline-app"
  for_each = { for app in try(local.workspace.pipelines, []) : app.name => app if try(app.codepipeline.enabled, false) }

  org_name        = local.workspace.org_name
  codecommit_repo = try(each.value.codecommit_repo, "")
  ecr_repo        = try(each.value.ecr_repo, "")
  deploy_app      = "${each.value.cluster_name}-${each.value.name}"
  buildspec_file  = try(each.value.buildspec_file, "buildspec.yml")
  appspec_file  = try(each.value.buildspec_file, "appspec.yaml")
  taskdef_file    = try(each.value.taskdef_file, "taskdef.json")
  connection_arn  = try(each.value.connection_arn, "")
  connection_source_type = try(each.value.connection_source_type, "")
  connection_location =  try(each.value.connection_location, "")
  branch_name =       try(each.value.branch_name, "master")
  approval    =       try(each.value.approval, true)
  connection_org_name =  try(each.value.connection_org_name, local.workspace.org_name)
  kms_key = aws_kms_key.codepipeline
  vpc_id = module.network[0].vpc_id
  subnet_ids = module.network[0].private_subnet_ids
  security_group_ids = [aws_security_group.allow_internal_alb[each.value.cluster_name].id]
  enable_vpc = try(each.value.enable_vpc, false)
  bucket_policy = try(each.value.codepipeline.bucket_policy, {})
  bucket_public_access_block = try(each.value.codepipeline.bucket_public_access_block, {})

}





module "s3_codepipeline_apps" {
  source   = "./codepipeline-frontend"
  for_each = { for app in local.workspace.frontend.s3_pipeline : app.name => app}

  org_name        = local.workspace.org_name
  codecommit_repo = try(each.value.codecommit_repo, "")
  connection_arn  = try(each.value.connection_arn, "")
  connection_source_type = try(each.value.connection_source_type, "")
  deploy_app      = "${local.workspace.environment_name}-${each.value.name}"
  connection_location =  try(each.value.connection_location, "")
  buildspec_file  = try(each.value.buildspec_file, "buildspec.yml")
  branch_name =       try(each.value.branch_name, "master")
  approval    =       try(each.value.approval, true)
  connection_org_name =  try(each.value.connection_org_name, local.workspace.org_name)
  kms_key = aws_kms_key.codepipeline
  deploy_bucket_name = "${each.value.deploy_bucket_name}${each.value.environment_name == "" ? "" : "-"}${try(each.value.environment_name, "")}"
  bucket_policy = try(each.value.bucket_policy, {})
  bucket_public_access_block = try(each.value.bucket_public_access_block, {})
}
