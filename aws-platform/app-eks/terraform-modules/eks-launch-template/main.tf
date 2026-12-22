resource "aws_launch_template" "default" {
  for_each               = { for node in var.node_groups : node.name => node if length(var.node_groups) > 0 }
  name                   = "template-${var.cluster_name}-${each.value.name}"
  description            = "Launch-Template for EKS node group ${each.value.name}"
  update_default_version = true

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size           = each.value.volume_size
      volume_type           = try(each.value.volume_type, "gp3")
      delete_on_termination = try(each.value.delete_on_termination, true)
      encrypted             = true
      kms_key_id            = var.kms_key_id
    }
  }

  monitoring {
    enabled = true
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "optional"
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "enabled"
  }

  network_interfaces {
    associate_public_ip_address = false
    delete_on_termination       = true
    security_groups             = [var.nodes_security_group_id]
  }

  tag_specifications {
    resource_type = "spot-instances-request"

    tags = {
      CustomTag = "EKS launch-template Default"
    }
  }

  tag_specifications {
    resource_type = "volume"

    tags = merge(each.value.tags, var.tags, {
      "Name": "${var.cluster_name}-node-group-${each.value.name}"
    })
  }

  tag_specifications {
    resource_type = "instance"

    tags = merge(each.value.tags, var.tags, {
      "Name": "${var.cluster_name}-node-group-${each.value.name}"
    })
  }

  tags = {
    CustomTag = "EKS launch-template Default"
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_launch_template" "karpenter" {
  count = var.karpenter.enabled ? 1 : 0

  name                   = "template-karpenter-${var.cluster_name}"
  description            = "Karpenter Launch-Template"
  update_default_version = true
  image_id               = data.aws_ami.eks_spot[0].image_id

  iam_instance_profile {
    name = "eks-fargate-${var.cluster_name}"
  }

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size           = try(var.karpenter.volume_size, 40)
      volume_type           = try(var.karpenter.volume_type, "gp3")
      delete_on_termination = try(var.karpenter.delete_on_termination, true)
      encrypted             = true
      kms_key_id            = var.kms_key_id
    }
  }

  monitoring {
    enabled = true
  }

  network_interfaces {
    associate_public_ip_address = false
    delete_on_termination       = true
    security_groups             = [var.nodes_security_group_id]
  }

  tag_specifications {
    resource_type = "spot-instances-request"

    tags = {
      CustomTag = "EKS template"
    }
  }

  tag_specifications {
    resource_type = "volume"

    tags = merge(var.karpenter.tags, var.tags)
  }

  tag_specifications {
    resource_type = "instance"

    tags = merge(var.karpenter.tags, var.tags)
  }

  tags = {
    CustomTag = "EKS launch-template Default"
  }

  user_data = base64encode(data.template_file.karpenter_user_data[0].rendered)

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_launch_template" "karpenter_x86" {
  count = var.karpenter.enabled ? 1 : 0

  name                   = "template-karpenter-${var.cluster_name}-x86"
  description            = "Karpenter Launch-Template"
  update_default_version = true
  image_id               = data.aws_ami.eks_spot_x86[0].image_id

  iam_instance_profile {
    name = "eks-fargate-${var.cluster_name}"
  }

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size           = try(var.karpenter.volume_size, 40)
      volume_type           = try(var.karpenter.volume_type, "gp3")
      delete_on_termination = try(var.karpenter.delete_on_termination, true)
      encrypted             = true
      kms_key_id            = var.kms_key_id
    }
  }

  monitoring {
    enabled = true
  }

  network_interfaces {
    associate_public_ip_address = false
    delete_on_termination       = true
    security_groups             = [var.nodes_security_group_id]
  }

  tag_specifications {
    resource_type = "spot-instances-request"

    tags = {
      CustomTag = "EKS launch-template Default"
    }
  }

  tag_specifications {
    resource_type = "volume"

    tags = merge(var.karpenter.tags, var.tags)
  }

  tag_specifications {
    resource_type = "instance"

    tags = merge(var.karpenter.tags, var.tags)
  }

  tags = {
    CustomTag = "EKS launch-template Default"
  }

  user_data = base64encode(data.template_file.karpenter_user_data[0].rendered)

  lifecycle {
    create_before_destroy = true
  }
}

data "template_file" "karpenter_user_data" {
  count    = var.karpenter.enabled ? 1 : 0
  template = file("${path.module}/templates/eks-userdata.sh.tpl")

  vars = {
    cluster_name        = var.cluster_name
    cluster_auth_base64 = var.cluster_certificate_authority
    cluster_endpoint    = var.cluster_endpoint
  }
}