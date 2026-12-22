resource "aws_lb" "alb" {
  count = var.type == "application" ? 1 : 0

  name                        = var.internal == true ? "alb-internal-${var.environment}-${var.name}" : "alb-${var.environment}-${var.name}"
  internal                    = var.internal
  load_balancer_type          = "application"
  security_groups             = [aws_security_group.alb[0].id]
  subnets                     = var.subnets
  
  enable_deletion_protection  = var.enable_deletion_protection

  drop_invalid_header_fields  = var.drop_invalid_header_fields

  idle_timeout                = var.idle_timeout

  # dynamic "access_logs" {
  #   for_each = compact([var.lb_access_logs_bucket])

  #   content {
  #     bucket  = var.lb_access_logs_bucket
  #     prefix  = var.lb_access_logs_prefix
  #     enabled = true
  #   }
  # }

  tags = {
    Name    = var.internal == true ? "alb-internal-${var.environment}-${var.name}" : "alb-${var.environment}-${var.name}"
    EnvName = var.environment
  }
}

resource "aws_lb_listener" "alb" {
  for_each          = { for listener in var.listeners : listener.name => listener if var.type == "application" }

  load_balancer_arn = aws_lb.alb[0].arn
  port              = each.value.port
  protocol          = each.value.protocol
  ssl_policy        = try(each.value.ssl_policy, "ELBSecurityPolicy-FS-1-2-Res-2020-10")
  certificate_arn   = each.value.protocol == "HTTPS" ? data.aws_acm_certificate.alb[each.value.certificate_domain].arn : ""

  default_action {
    type            = "fixed-response"

    fixed_response {
      content_type = "text/plain"
      message_body = "No rule on LB"
      status_code   = 555
    }
  }
}

resource "aws_lb_listener" "alb_http_redirect" {
  count = var.alb_http_listener ? 1 : 0

  load_balancer_arn = aws_lb.alb[0].arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

resource "aws_lb_target_group" "alb" {
  for_each          = { for target_group in var.target_groups : target_group.name => target_group if var.type == "application" }

  name              = substr("tg-${var.environment}-${each.value.name}-${each.value.port}-${random_string.alb_prefix[0].result}", 0, 32)
  port              = try(each.value.port, 80)
  protocol          = try(each.value.protocol, "HTTP")
  vpc_id            = var.vpc_id
  
  health_check {
    matcher         = try(each.value.health_matcher, 200)
    path            = try(each.value.health_path, "/")
    
  }

  lifecycle {
    create_before_destroy = true
  }

  stickiness {
    enabled         = var.stickiness_enabled
    type            = var.stickiness_type
    cookie_duration = var.stickiness_duration
  }

  tags = {
    Name        = "tg-${var.environment}-${each.value.name}-${each.value.port}"
    LoadBalance = var.internal == true ? "alb-internal-${var.environment}-${var.name}" : "alb-${var.environment}-${var.name}"
    EnvName     = var.environment
  }
}

resource "aws_lb_listener_rule" "alb" {
  for_each            = { for rule in var.rules : rule.name => rule if var.type == "application" }
  
  listener_arn        = aws_lb_listener.alb[each.value.listener_name].arn

  action {
    type              = "forward"
    target_group_arn  = aws_lb_target_group.alb[each.value.name].arn
  }

  dynamic "condition" {
    for_each          = length(try(each.value.paths, [])) > 0 ? [each.value.paths] : []
    content {
      path_pattern {
        values        = toset(condition.value)
      }
    }
  }

  condition {
    host_header {
      values          = each.value.hostnames
    }
  }
}

resource "aws_lb_target_group_attachment" "alb" {
  for_each          = { for instance in var.instances : instance.name => instance if var.type == "application" && try(instance.instance_id, "") != "" }

  target_group_arn  = aws_lb_target_group.alb[each.value.target_group_name].arn
  target_id         = each.value.instance_id
  port              = each.value.port
  depends_on        = [aws_lb_target_group.alb]
}

resource "random_string" "alb_prefix" {
  count             = var.type == "application" ? 1 : 0

  length            = 4
  upper             = false
  special           = false
}
