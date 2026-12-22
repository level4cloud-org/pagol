resource "aws_launch_template" "asg" {
  for_each = { for asg in var.asg : asg.name => asg }

  name_prefix   = "asg-${var.environment_name}-${each.value.name}"
  image_id      = try(each.value.image_id, data.aws_ami.amzn.image_id)
  instance_type = length(try(each.value.instance_types, var.instance_types)) == 0 ? "t2.micro" : try(each.value.instance_types[0], var.instance_types[0])
  key_name      = aws_key_pair.generated_key[0].key_name

  iam_instance_profile {
    name = aws_iam_instance_profile.asg.name
  }

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size = try(each.value.instance_volume_size_root, var.instance_volume_size_root)
    }
  }

  vpc_security_group_ids = concat(tolist([try(aws_security_group.asg_nodes[each.key].id, null)]), try(each.value.security_group_ids, var.security_group_ids))

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_autoscaling_group" "asg" {
  for_each = { for asg in var.asg : asg.name => asg }

  name = "asg-${var.environment_name}-${each.value.name}"

  mixed_instances_policy {
    launch_template {
      launch_template_specification {
        launch_template_id = aws_launch_template.asg[each.key].id
        version            = "$Latest"
      }

      dynamic "override" {
        for_each = try(each.value.instance_types, var.instance_types)
        content {
          instance_type = override.value
        }
      }
    }

    instances_distribution {
      spot_instance_pools                      = 3
      on_demand_base_capacity                  = try(each.value.on_demand_base_capacity, var.on_demand_base_capacity)
      on_demand_percentage_above_base_capacity = try(each.value.on_demand_percentage, var.on_demand_percentage)
    }
  }

  vpc_zone_identifier = var.private_subnet_ids

  min_size = try(each.value.asg_min, var.asg_min)
  max_size = try(each.value.asg_max, var.asg_max)

  protect_from_scale_in = try(each.value.asg_protect_from_scale_in, var.asg_protect_from_scale_in)

  dynamic "tag" {
    for_each = try(each.value.tags, [])
    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }

  target_group_arns         = concat(try([aws_lb_target_group.asg_default_https[each.key].arn], []), try(each.value.target_group_arns, var.target_group_arns))
  health_check_grace_period = try(each.value.asg_health_check_grace_period, var.asg_health_check_grace_period)
  default_cooldown          = try(each.value.asg_default_cooldown, var.asg_default_cooldown)

  lifecycle {
    create_before_destroy = true
  }
}

resource "tls_private_key" "algorithm" {
  count     = var.ec2_key_enabled ? 1 : 0
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "generated_key" {
  count      = var.ec2_key_enabled ? 1 : 0
  key_name   = "${var.environment_name}-${var.name}-key"
  public_key = tls_private_key.algorithm[0].public_key_openssh
}

resource "local_file" "private_key" {
  count = var.ec2_key_enabled ? 1 : 0

  content  = tls_private_key.algorithm[0].private_key_pem
  filename = "${var.environment_name}-${var.name}-key.pem"
}
