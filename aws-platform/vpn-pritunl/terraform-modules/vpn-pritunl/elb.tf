# SG
resource "aws_security_group" "elb_vpn" {
  name_prefix = "${var.name}-sg"
  vpc_id      = var.vpc_id

  dynamic "egress" {
    for_each    = var.load_balance_config.internet_access ? [""] : []
    content {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }

  dynamic "ingress" {
    for_each = try(var.load_balance_config.ingress_rules, [])
    content {
      from_port       = ingress.value.from_port
      to_port         = ingress.value.to_port
      protocol        = ingress.value.protocol
      description     = ingress.value.name
      cidr_blocks     = length(ingress.value.cidr_blocks) > 0 ? ingress.value.cidr_blocks : null
      security_groups = length(ingress.value.security_group_ids) > 0 ? ingress.value.security_group_ids : null
    }
  }
}

# ELB
resource "aws_lb" "elb_vpn" {
  name                             = var.load_balance_config.name
  load_balancer_type               = var.load_balance_config.type
  enable_cross_zone_load_balancing = var.load_balance_config.type == "application" ? true : var.load_balance_config.enable_cross_zone_load_balancing
  security_groups                  = var.load_balance_config.type == "application" ? [aws_security_group.elb_vpn.id] : []
  
  subnets = var.public_subnet_ids

  tags = {
    Name        = var.load_balance_config.name
    Environment = var.load_balance_config.env
  }
}

resource "aws_lb_target_group" "vpn" {
  for_each    = {for idx, target in var.load_balance_config.targets: idx => target}
  name        = "${each.value.name}-${aws_lb.elb_vpn.name}"
  port        = each.value.target_port
  protocol    = each.value.target_protocol
  vpc_id      = var.vpc_id
  target_type = each.value.target_type
}

resource "aws_lb_target_group_attachment" "vpn" {
  for_each          = {for idx, target in var.load_balance_config.targets: idx => target}
  target_group_arn  = aws_lb_target_group.vpn[each.key].arn
  target_id         = each.value.target_type == "ip" ? aws_instance.vpn.private_ip : each.value.targetId
}

resource "aws_lb_listener" "vpn" {
  for_each           = {for idx, target in var.load_balance_config.targets: idx => target}
  load_balancer_arn  = aws_lb.elb_vpn.arn
  port               = each.value.target_port
  certificate_arn    = each.value.listener_protocol == "TLS" ? var.certificate_arn : null
  protocol           = each.value.listener_protocol

  default_action {
    type             = "forward"
    target_group_arn  = aws_lb_target_group.vpn[each.key].arn
  }
  
  depends_on = [aws_lb.elb_vpn]
}