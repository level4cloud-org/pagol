module "codepipeline_workers" {
  source   = "./codepipeline-worker"
  for_each = { for worker in local.workspace.ecs.workers : worker.name => worker if try(worker.codepipeline, false) }

  org_name        = local.workspace.org_name
  service_name    = each.value.name
  codecommit_repo = each.value.codecommit_repo
  ecr_repo        = each.value.ecr_repo
  cluster_name    = each.value.cluster_name
  deploy_worker   = "${each.value.cluster_name}-${each.value.name}"
  buildspec_file  = try(each.value.buildspec_file, "buildspec.yml")
  imagedef_file   = try(each.value.imagedef_file, "imagedef.json")
  connection_arn  = try(each.value.connection_arn, "")
  kms_key         = aws_kms_key.codepipeline
}
