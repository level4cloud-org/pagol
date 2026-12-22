resource "aws_lb" "asg" {
  count = var.alb ? 1 : 0

  load_balancer_type         = "application"
  internal                   = var.alb_intenral
  name                       = "asg-${var.environment_name}-${var.name}"
  subnets                    = var.alb_intenral ? var.private_subnet_ids : var.public_subnet_ids
  drop_invalid_header_fields = var.alb_drop_invalid_header_fields
  enable_deletion_protection = var.alb_enable_deletion_protection

  security_groups = [aws_security_group.alb[0].id, ]

  idle_timeout = 400

  dynamic "access_logs" {
    for_each = compact([var.lb_access_logs_bucket])

    content {
      bucket  = var.lb_access_logs_bucket
      prefix  = var.lb_access_logs_prefix
      enabled = true
    }
  }

  tags = {
    Name = "asg-${var.environment_name}-${var.name}"
  }
}

resource "aws_lb_listener" "asg_https" {
  count = var.alb ? 1 : 0

  load_balancer_arn = aws_lb.asg[0].arn
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = var.alb_ssl_policy
  certificate_arn   = var.certificate_arn

  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "application/json"
      message_body = jsonencode({
        "ok" = "200"
      })
      status_code = 200
    }
    # target_group_arn = aws_lb_target_group.asg_default_https[0].arn
  }
}

resource "aws_lb_listener" "asg_http_redirect" {
  count = var.alb && var.alb_http_listener ? 1 : 0

  load_balancer_arn = aws_lb.asg[0].arn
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

resource "random_string" "alb_prefix" {
  for_each = { for asg in var.asg : asg.name => asg if var.alb }

  length  = 4
  upper   = false
  special = false
}

resource "aws_lb_target_group" "asg_default_http" {
  for_each = { for asg in var.asg : asg.name => asg if var.alb && var.alb_http_listener }

  name     = replace(substr("asg-${var.environment_name}-${each.value.name}-default-http-${random_string.alb_prefix[each.key].result}", 0, 32), "/-+$/", "")
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id
  
  health_check {
    matcher = each.value.status_code
    
  }
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_lb_target_group" "asg_default_https" {
  for_each = { for asg in var.asg : asg.name => asg if var.alb }

  name     = replace(substr("ecs-${var.environment_name}-${each.value.name}-default-https-${random_string.alb_prefix[each.key].result}", 0, 32), "/-+$/", "")
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id
  health_check {
    matcher = each.value.status_code

  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_lb_listener_rule" "asg_https_rule" {
  for_each = { for asg in var.asg : asg.name => asg if var.alb }

  listener_arn = aws_lb_listener.asg_https[0].arn

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.asg_default_https[each.key].arn
  }

  dynamic "condition" {
    for_each = length(try(each.value.paths, [])) > 0 ? [each.value.paths] : []
    content {
      path_pattern {
        values = toset(condition.value)
      }
    }
  }

  condition {
    host_header {
      values = [each.value.hostname]
    }
  }
}
