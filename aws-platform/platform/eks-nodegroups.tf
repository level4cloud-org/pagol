locals  {
  node_groups_config = {
    shared-services = {

      az1 = {
        desired_capacity = try(local.workspace.eks.az1.desired_capacity,null)
        max_capacity     = try(local.workspace.eks.az1.max_capacity,null)
        min_capacity     = try(local.workspace.eks.az1.min_capacity,null)
        instance_types   = try(local.workspace.eks.az1.instance_types,null)
        capacity_type    = "SPOT"

        launch_template_id      = try(aws_launch_template.default[0].id,null)
        launch_template_version = try(aws_launch_template.default[0].default_version,null)

        k8s_labels = {
          Environment = try(local.workspace.eks.az1.name,null)
        }
        additional_tags = {
          CustomTag = try("EKS ${local.workspace.eks.name}",null)
          Name      = try(local.workspace.eks.az1.name, null)
        }

      }


      az2 = {
        desired_capacity = try(local.workspace.eks.az2.desired_capacity,null)
        max_capacity     = try(local.workspace.eks.az2.max_capacity,null)
        min_capacity     = try(local.workspace.eks.az2.min_capacity,null)
        instance_types   = try(local.workspace.eks.az2.instance_types,null)
        capacity_type    = try("SPOT",null)

        launch_template_id      = try(aws_launch_template.default[0].id,null)
        launch_template_version = try(aws_launch_template.default[0].default_version,null)

        k8s_labels = {
          Environment = try(local.workspace.eks.az2.name,null)
        }
        additional_tags = {
          CustomTag = try("EKS ${local.workspace.eks.name}",null)
          Name      = try(local.workspace.eks.az2.name, null)
        }

      }

      az3 = {
        desired_capacity = try(local.workspace.eks.az3.desired_capacity,null)
        max_capacity     = try(local.workspace.eks.az3.max_capacity,null)
        min_capacity     = try(local.workspace.eks.az3.min_capacity,null)
        instance_types   = try(local.workspace.eks.az3.instance_types,null)
        capacity_type    = try("SPOT",null)

        launch_template_id      = try(aws_launch_template.default[0].id,null)
        launch_template_version = try(aws_launch_template.default[0].default_version,null)

        k8s_labels = {
          Environment = try(local.workspace.eks.az3.name,null)
        }
        additional_tags = {
          CustomTag = try("EKS ${local.workspace.eks.name}",null)
          Name      = try(local.workspace.eks.az3.name, null)
        }

      }      

    }
  }
}    