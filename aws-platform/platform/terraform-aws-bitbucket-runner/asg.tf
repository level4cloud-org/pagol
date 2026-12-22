resource "aws_autoscaling_group" "bitbucket_runner" {
  name                = "asg-bitbucket-runner"
  vpc_zone_identifier = var.subnet_ids

  desired_capacity          = "1"
  max_size                  = "1"
  min_size                  = "1"
  health_check_grace_period = 0
  capacity_rebalance  = var.capacity_rebalance

  mixed_instances_policy {
    launch_template {
      launch_template_specification {
        launch_template_id = aws_launch_template.bitbucket_runner.id
        version            = "$Latest"
      }

      dynamic "override" {
        for_each = var.instance_types
        content {
          instance_type = override.value
        }
      }
    }

    instances_distribution {
      spot_instance_pools                      = var.spot_instance_pools
      on_demand_base_capacity                  = var.on_demand_base_capacity
      on_demand_percentage_above_base_capacity = var.on_demand_percentage
      spot_allocation_strategy                 = var.spot_allocation_strategy
    }
  }

  lifecycle {
    ignore_changes = [
      desired_capacity,
      max_size,
      min_size
    ]
  }

  tag {
    key                 = "Name"
    value               = "bitbucket-runner"
    propagate_at_launch = true
  }
}
