module "bitbucket_runner" {
  count  = try(local.workspace.bitbucket_runner.enabled, false) ? 1 : 0
  source = "./terraform-aws-bitbucket-runner"

  vpc_id               = module.network[0].vpc_id
  subnet_ids           = module.network[0].private_subnet_ids
  instance_types       = try(local.workspace.bitbucket_runner.instance_types, [])
  iam_instance_profile = "InfraDeployInstanceProfile"
  userdata             =  "${file("bitbucket-runner-userdata.sh")}"
  capacity_rebalance = false
  spot_instance_pools = 0
  spot_allocation_strategy = "capacity-optimized"
  image_id = try(local.workspace.bitbucket_runner.image_id, "")
}
