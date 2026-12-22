resource "aws_lb_target_group" "alb" {
  for_each = { for tg in var.targets_alb : tg.name => tg  }
  name_prefix = each.value.name
  target_type = "alb"
  protocol = each.value.protocol
  vpc_id = var.vpc_id
  port = each.value.port_tg
  # health_check {
  #   matcher = "200-499"    
  # }
}

resource "aws_lb_target_group_attachment" "alb" {
  for_each = { for tg in var.targets_alb : tg.name => tg  }
  target_group_arn = aws_lb_target_group.alb[each.value.name].arn
  target_id = each.value.alb_arn
  port = each.value.port_tg  
}


resource "aws_lb_listener" "tcp" {
  for_each = { for tg in var.targets_alb : tg.name => tg  }

  load_balancer_arn = var.nlb_arn
  port              = each.value.port_listener
  protocol          = each.value.protocol

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.alb[each.value.name].arn
  }
}


resource "aws_api_gateway_vpc_link" "rest" {
  depends_on = [
    aws_lb_listener.tcp
  ]
  name        = var.name
  description = var.description
  target_arns = [var.nlb_arn]
}