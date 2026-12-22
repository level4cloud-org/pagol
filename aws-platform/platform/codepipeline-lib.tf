
resource "aws_security_group" "allow_internal_alb" {
  for_each = { for cluster in local.workspace.ecs.clusters : cluster.name => cluster }
  name        = "allow_ALB_${each.value.name}"
  description = "Allow Internal inbound traffic"
  vpc_id      = module.network[0].vpc_id


  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  tags = {
    Name = "allow_internal"
  }
}



module "codepipeline_libs" {
  source   = "./codepipeline-libs"
  for_each = { for lib in try(local.workspace.ecs.libs,[]) : lib.name => lib}

  org_name        = local.workspace.org_name
  codecommit_repo = try(each.value.codecommit_repo, "")
  deploy_app      = "${each.value.name}"
  buildspec_file  = try(each.value.buildspec_file, "buildspec.yml")
  connection_arn  = try(each.value.connection_arn, "")
  connection_source_type = try(each.value.connection_source_type, "")
  connection_location =  try(each.value.connection_location, "")
  branch_name =       try(each.value.branch_name, "master")
  approval    =       try(each.value.approval, true)
  connection_org_name =  try(each.value.connection_org_name, local.workspace.org_name)
  kms_key = aws_kms_key.codepipeline
  vpc_id = module.network[0].vpc_id
  subnet_ids = module.network[0].private_subnet_ids
  security_group_ids = [aws_security_group.allow_internal_alb[each.value.allowed_cluster].id]
}
