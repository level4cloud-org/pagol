locals {
  node_groups = {
    "${terraform.workspace}" = {
      for node in local.configuration.node_groups : node.name => {
        name                    = node.name
        desired_size            = try(node.desired_size, null)
        min_size                = try(node.min_size, null)
        max_size                = try(node.max_size, null)
        instance_types          = try(node.instance_types, null)
        capacity_type           = try(node.capacity_type, "SPOT")
        launch_template_id      = try(module.eks_launch_template[0].id[node.name], null)
        launch_template_version = try(module.eks_launch_template[0].default_version[node.name], null)
        labels                  = try(node.labels, {})
        taints                  = try(node.taints, {})
        tags                    = try(node.tags, {})
        create_iam_role         = false
        iam_role_arn            = try(module.eks_node_iam_role[0].arn, null)
      } 
    }
  }

  default_auth_roles = [
    {
      groups   = ["system:masters"]
      rolearn  = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/InfraDeployAccess"
      username = "Administrator"
    },
    {
      groups   = ["system:masters"]
      rolearn  = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${local.configuration.organization_name}DNXAccess"
      username = "Administrator"
    },
    {
      groups   = ["system:masters"]
      rolearn  = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/AdministratorAccess"
      username = "Administrator"
    }
  ]
}