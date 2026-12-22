resource "aws_security_group" "asg_nodes" {
  for_each = { for asg in var.asg : asg.name => asg }

  name        = "asg-${var.environment_name}-${each.value.name}-nodes"
  description = "SG for ASG nodes"
  vpc_id      = var.vpc_id

  tags = {
    Name = "asg-${var.environment_name}-${each.value.name}-nodes"
  }
}

resource "aws_security_group_rule" "all_from_alb_to_asg_nodes" {
  for_each = { for asg in var.asg : asg.name => asg if var.alb }

  description              = "from ALB"
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  security_group_id        = aws_security_group.asg_nodes[each.key].id
  source_security_group_id = aws_security_group.alb[0].id
}

resource "aws_security_group_rule" "all_from_asg_nodes_to_asg_nodes" {
  for_each = { for asg in var.asg : asg.name => asg }

  description              = "Traffic between asg nodes"
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  security_group_id        = aws_security_group.asg_nodes[each.key].id
  source_security_group_id = aws_security_group.asg_nodes[each.key].id
}

resource "aws_security_group_rule" "all_from_asg_nodes_world" {
  for_each = { for asg in var.asg : asg.name => asg }

  description       = "Traffic to internet"
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  security_group_id = aws_security_group.asg_nodes[each.key].id
  cidr_blocks       = ["0.0.0.0/0"]
}

resource "aws_security_group_rule" "rdp_from_vpn_sg" {
  for_each = { for asg in var.asg : asg.name => asg if var.vpn_security_group_id != "" }

  description              = "VPN Access"
  type                     = "ingress"
  from_port                = 3389
  to_port                  = 3389
  protocol                 = "tcp"
  security_group_id        = aws_security_group.asg_nodes[each.key].id
  source_security_group_id = var.vpn_security_group_id
}

resource "aws_security_group_rule" "rdp_from_vpn_cidr" {
  for_each = { for asg in var.asg : asg.name => asg if var.vpn_cidr != [] }

  description       = "VPN Access"
  type              = "ingress"
  from_port         = 3389
  to_port           = 3389
  protocol          = "tcp"
  cidr_blocks       = var.vpn_cidr
  security_group_id = aws_security_group.asg_nodes[each.key].id
}

resource "aws_security_group_rule" "rdp_from_local_cidr" {
  for_each = { for asg in var.asg : asg.name => asg if var.cidr_blocks != [] }

  description       = "Access from CIDR Block"
  type              = "ingress"
  from_port         = 3389
  to_port           = 3389
  protocol          = "tcp"
  cidr_blocks       = var.cidr_blocks
  security_group_id = aws_security_group.asg_nodes[each.key].id
}

resource "aws_security_group" "alb" {
  count = var.alb ? 1 : 0

  name        = "asg-${var.environment_name}-${var.name}-lb"
  description = "SG for ASG ALB"
  vpc_id      = var.vpc_id

  tags = {
    Name = "asg-${var.environment_name}-${var.name}-lb"
  }
}

resource "aws_security_group_rule" "http_from_world_to_alb" {
  count = var.alb ? 1 : 0

  description       = "HTTP Redirect ASG ALB"
  type              = "ingress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  security_group_id = aws_security_group.alb[0].id
  cidr_blocks       = ["0.0.0.0/0"]
}

resource "aws_security_group_rule" "https_from_world_to_alb" {
  count = var.alb ? 1 : 0

  description       = "HTTPS ASG ALB"
  type              = "ingress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  security_group_id = aws_security_group.alb[0].id
  cidr_blocks       = ["0.0.0.0/0"]
}

resource "aws_security_group_rule" "to_asg_nodes" {
  for_each = { for asg in var.asg : asg.name => asg if var.alb }

  description              = "Traffic to ASG Nodes"
  type                     = "egress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  security_group_id        = aws_security_group.alb[0].id
  source_security_group_id = aws_security_group.asg_nodes[each.key].id
}
