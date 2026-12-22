locals {
  mapping = [for i, eip in aws_eip.lb : { allocation_id : eip.id, subnet_id : tolist(var.subnet_mapping)[i] }]
}
resource "aws_eip" "lb" {
  count = length(var.subnet_mapping)
  vpc   = true
  tags = {
    Name    = "eip-nlb-${var.environment}-${var.name}"
    EnvName = var.environment
  }
}

resource "aws_lb" "nlb" {
  count = var.type == "network" ? 1 : 0

  load_balancer_type               = "network"
  internal                         = var.internal
  name                             = "nlb-${var.environment}-${var.name}"
  subnets                          = var.subnets
  enable_cross_zone_load_balancing = true

  dynamic "subnet_mapping" {
    for_each = local.mapping

    content {
      subnet_id     = subnet_mapping.value.subnet_id
      allocation_id = lookup(subnet_mapping.value, "allocation_id", null)
    }
  }


  tags = {
    Name = "nlb-${var.environment}-${var.name}"
    EnvName = var.environment
  }
}

resource "aws_lb_listener" "tcp" {
  for_each = { for target_group in var.target_groups : target_group.name => target_group if var.type == "network" }

  load_balancer_arn = aws_lb.nlb[0].arn
  port              = each.value.port
  protocol          = try(each.value.protocol, "TCP")

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.nlb[each.value.name].arn
  }
}


resource "aws_lb_target_group" "nlb" {
  for_each = { for target_group in var.target_groups : target_group.name => target_group if var.type == "network" }

  name              = substr("tg-${var.environment}-${each.value.name}-${each.value.port}-${random_string.nlb_prefix[0].result}", 0, 32)
  port              = each.value.port
  protocol          = try(each.value.protocol, "TCP")
  vpc_id            = var.vpc_id
  target_type       = try(each.value.target_type, "instance")
  proxy_protocol_v2 = try(each.value.proxy_protocol_v2, false)
  lifecycle {
    create_before_destroy = true
  }

  health_check {
    enabled  = each.value.protocol == "UDP" ? false : true
    port     = each.value.port
    protocol = each.value.protocol
  }
  tags = {
    Name        = "tg-${var.environment}-${each.value.name}-${each.value.port}"
    LoadBalance = "nlb-${var.environment}-${var.name}"
    EnvName     = var.environment
  }

}

resource "aws_lb_target_group_attachment" "nlb" {
  for_each = { for target_group in var.target_groups : target_group.name => target_group if var.type == "network" && try(target_group.instance_id, "") != "" }

  target_group_arn = aws_lb_target_group.nlb[each.value.name].arn
  target_id        = each.value.instance_id
  port             = each.value.port
  depends_on       = [aws_lb_target_group.nlb]
}

resource "random_string" "nlb_prefix" {
  count = var.type == "network" ? 1 : 0

  length  = 4
  upper   = false
  special = false
}
