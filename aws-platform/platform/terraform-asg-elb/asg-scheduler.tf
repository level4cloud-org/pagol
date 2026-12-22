resource "aws_autoscaling_schedule" "asg_stop" {
  for_each = { for asg in var.asg : asg.name => asg if try(asg.enable_schedule, false) || var.enable_schedule }

  scheduled_action_name  = "asg-${each.value.name}-stop"
  min_size               = 0
  max_size               = 0
  desired_capacity       = 0
  autoscaling_group_name = aws_autoscaling_group.asg[each.key].name
  recurrence             = try(each.value.schedule_cron_stop, var.schedule_cron_stop)
}

resource "aws_autoscaling_schedule" "asg_start" {
  for_each = { for asg in var.asg : asg.name => asg if try(asg.enable_schedule, false) || var.enable_schedule }

  scheduled_action_name  = "asg-${each.value.name}-start"
  min_size               = try(each.value.asg_min, var.asg_min)
  max_size               = try(each.value.asg_max, var.asg_max)
  desired_capacity       = try(each.value.asg_min, var.asg_min)
  autoscaling_group_name = aws_autoscaling_group.asg[each.key].name
  recurrence             = try(each.value.schedule_cron_start, var.schedule_cron_start)
}
