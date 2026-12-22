resource "aws_lb_listener_rule" "green" {
  for_each         = { for cont in var.container_port_map : cont.name => cont }
  listener_arn = var.alb_listener_https_arn

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.green[each.value.name].arn
  }

  dynamic "condition" {
    for_each = length(each.value.paths) > 0 ? [each.value.paths] : []
    content {
      path_pattern {
        values = toset(condition.value)
      }
    }
  }

  dynamic "condition" {
    for_each = length(each.value.hostnames) > 0 ? [each.value.hostnames] : []
    content {
      host_header {
        values = toset(condition.value)
      }
    }
  }

  dynamic "condition" {
    for_each = length(try(each.value.source_ips,[])) > 0 ? [each.value.source_ips] : []
    content {
      source_ip {
        values = toset(condition.value)
      }
    }
  }

  dynamic "condition" {
    for_each = try(each.value.http_header,[])
    content {
      http_header {
        http_header_name = condition.value.name
        values           = condition.value.values
      }
    }
  }

  lifecycle {
    ignore_changes = [
      action[0].target_group_arn
    ]
  }

  # priority = try(
  #   aws_lb_listener_rule.path_redirects[length(aws_lb_listener_rule.path_redirects) - 1].priority + 1,
  #   try(
  #     aws_lb_listener_rule.green_auth_oidc[0].priority + 1, var.alb_priority != 0 ? var.alb_priority : null
  #   )
  # )
}

resource "aws_lb_listener_rule" "blue" {
  for_each         = { for cont in var.container_port_map : cont.name => cont }
  listener_arn = var.test_traffic_route_listener_arn

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.blue[each.value.name].arn
  }

  dynamic "condition" {
    for_each = length(each.value.paths) > 0 ? [each.value.paths] : []
    content {
      path_pattern {
        values = toset(condition.value)
      }
    }
  }

  dynamic "condition" {
    for_each = length(each.value.hostnames) > 0 ? [each.value.hostnames] : []
    content {
      host_header {
        values = toset(condition.value)
      }
    }
  }

  lifecycle {
    ignore_changes = [
      action[0].target_group_arn
    ]
  }

  priority = var.alb_priority != 0 ? var.alb_priority + 1 : null
}

# resource "aws_lb_listener_rule" "redirects" {
#   count        = length(compact(split(",", var.hostname_redirects)))
#   listener_arn = var.alb_listener_https_arn

#   action {
#     type = "redirect"

#     redirect {
#       host        = var.hostnames[0]
#       port        = "443"
#       protocol    = "HTTPS"
#       status_code = "HTTP_301"
#     }
#   }

#   condition {
#     host_header {
#       values = [element(split(",", var.hostname_redirects), count.index)]
#     }
#   }
# }

# resource "aws_lb_listener_rule" "path_redirects" {
#   count        = length(var.redirects)
#   listener_arn = var.alb_listener_https_arn

#   action {
#     type = "redirect"

#     redirect {
#       path        = keys(var.redirects)[count.index]
#       port        = "443"
#       protocol    = "HTTPS"
#       status_code = "HTTP_301"
#     }
#   }

#   condition {
#     path_pattern {
#       values = [values(var.redirects)[count.index]]
#     }
#   }

#   priority = try(aws_lb_listener_rule.green_auth_oidc[0].priority + 1,
#     var.alb_priority != 0 ? var.alb_priority : null
#   )
# }

# Generate a random string to add it to the name of the Target Group
resource "random_string" "alb_prefix" {
  for_each         = { for cont in var.container_port_map : cont.name => cont }
  length  = 4
  upper   = false
  special = false
}

resource "aws_lb_target_group" "green" {
  for_each         = { for cont in var.container_port_map : cont.name => cont }
  name                 = var.compat_keep_target_group_naming ? "${var.cluster_name}-${var.name}-gr" : format("%s-gr-%s", substr("${var.cluster_name}-${var.name}", 0, 24), random_string.alb_prefix[each.value.name].result)
  port                 = try(each.value.port,80)
  protocol             = try(each.value.protocol,"HTTP")
  vpc_id               = var.vpc_id
  deregistration_delay = 10
  target_type          = var.launch_type == "FARGATE" ? "ip" : "instance"

  health_check {
    path                = each.value.healthcheck_path
    matcher             = each.value.healthcheck_matcher
    interval            = try(each.value.healthcheck_interval,10)
    healthy_threshold   = try(each.value.healthy_threshold, 3)
    unhealthy_threshold = try(each.value.unhealthy_threshold, 3)
    timeout             = try(each.value.healthcheck_timeout, 5)
    protocol            = try(each.value.protocol, "HTTP")
  }

  dynamic "stickiness" {
    for_each = try(each.value.dynamic_stickiness,[])
    iterator = stickiness

    content {
      cookie_duration = stickiness.value.cookie_duration
      cookie_name     = stickiness.value.cookie_name
      type            = stickiness.value.type
    }
  }
}

resource "aws_lb_target_group" "blue" {
  for_each         = { for cont in var.container_port_map : cont.name => cont }
  name                 = var.compat_keep_target_group_naming ? "${var.cluster_name}-${var.name}-bl" : format("%s-bl-%s", substr("${var.cluster_name}-${var.name}", 0, 24), random_string.alb_prefix[each.value.name].result)
  port                 = try(each.value.port,80)
  protocol             = try(each.value.protocol,"HTTP")
  vpc_id               = var.vpc_id
  deregistration_delay = 10
  target_type          = var.launch_type == "FARGATE" ? "ip" : "instance"

  health_check {
    path                = each.value.healthcheck_path
    matcher             = each.value.healthcheck_matcher
    interval            = try(each.value.healthcheck_interval,10)
    healthy_threshold   = try(each.value.healthy_threshold, 3)
    unhealthy_threshold = try(each.value.unhealthy_threshold, 3)
    timeout             = try(each.value.healthcheck_timeout, 5)
    protocol            = try(each.value.protocol, "HTTP")
  }

  dynamic "stickiness" {
    for_each = try(each.value.dynamic_stickiness,[])
    iterator = stickiness

    content {
      cookie_duration = stickiness.value.cookie_duration
      cookie_name     = stickiness.value.cookie_name
      type            = stickiness.value.type
    }
  }
}
