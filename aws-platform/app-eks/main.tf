module "eks_node_iam_role" {
  count  = local.configuration.create_cluster ? 1 : 0
  source = "./terraform-modules/eks-node-iam-role"

  iam_role_name = "eks-workers-${local.configuration.name}-${local.configuration.aws_region}"
  tags          = local.configuration.tags

  iam_role_additional_policies = try(["arn:aws:iam::839318532592:policy/ci-deploy-policy", "arn:aws:iam::aws:policy/SecretsManagerReadWrite"])
}


module "eks_cluster" {
  count  = local.configuration.create_cluster ? 1 : 0
  source = "./terraform-modules/eks-cluster"
  
  cluster_name                            = local.configuration.name
  cluster_version                         = local.configuration.version
  cluster_enabled_log_types               = local.configuration.log_types
  cluster_endpoint_public_access          = true
  cluster_endpoint_public_access_cidrs    = local.configuration.endpoint_public_access_cidrs
  cluster_security_group_additional_rules = try(local.configuration.security_group_additional_rules, {})
  aws_auth_roles                          = concat(local.default_auth_roles, try(local.configuration.aws_auth.roles, []))
  aws_auth_users                          = try(local.configuration.aws_auth.users, [])
  aws_auth_accounts                       = try(local.configuration.aws_auth.accounts, [])
  eks_managed_node_groups                 = local.node_groups[terraform.workspace]
  fargate_profile_defaults                = local.configuration.fargate.enabled ? local.configuration.fargate.profiles : {}
  enable_irsa                             = true
  openid_connect_audiences                = ["sts.amazonaws.com"]
  custom_oidc_thumbprints                 = ["9e99a48a9960b14926bb7f3b02e22da2b0ab7280"]
  region                                  = local.configuration.aws_region
  subnet_ids                              = slice(data.terraform_remote_state.stack["platform"].outputs.private_subnet_ids, 0, local.configuration.number_of_subnets)
  vpc_id                                  = data.terraform_remote_state.stack["platform"].outputs.vpc_id
  tags                                    = local.configuration.tags
}


module "eks_kms_ebs" {
  count  = local.configuration.create_cluster ? 1 : 0
  source = "./terraform-modules/eks-kms-ebs"

  account_id           = data.aws_caller_identity.current.account_id
  cluster_iam_role_arn = try(module.eks_cluster[0].cluster_iam_role_arn, null)
}


module "eks_launch_template" {
  count  = local.configuration.create_cluster ? 1 : 0
  source = "./terraform-modules/eks-launch-template"

  cluster_name                  = module.eks_cluster[0].cluster_name
  cluster_certificate_authority = module.eks_cluster[0].cluster_certificate_authority_data
  cluster_endpoint              = module.eks_cluster[0].cluster_endpoint
  eks_version                   = local.configuration.version
  node_groups                   = local.configuration.node_groups
  kms_key_id                    = module.eks_kms_ebs[0].key_arn
  nodes_security_group_id       = module.eks_cluster[0].node_security_group_id
  karpenter                     = local.configuration.karpenter
  tags                          = local.configuration.tags
}