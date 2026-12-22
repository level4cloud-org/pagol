resource "aws_security_group" "alb" {
  count = var.type == "application" ? 1 : 0

  name        = var.internal == true ? "alb-internal-${var.environment}-${var.name}" : "alb-${var.environment}-${var.name}"
  description = var.internal == true ? "SG for alb-internal-${var.environment}-${var.name}" : "SG for alb-${var.environment}-${var.name}"
  vpc_id      = var.vpc_id

  tags = {
    Name = var.internal == true ? "alb-internal-${var.environment}-${var.name}" : "alb-${var.environment}-${var.name}"
    EnvName = var.environment
  }
}

resource "aws_security_group_rule" "alb_ingress" {
  for_each = { for listener in var.listeners : listener.name => listener if var.type == "application" }

  description       = "Traffic from ${each.value.ingress_cidr_block}"
  type              = "ingress"
  from_port         = each.value.port
  to_port           = each.value.port
  protocol          = each.value.ingress_protocol
  security_group_id = aws_security_group.alb[0].id
  cidr_blocks       = [each.value.ingress_cidr_block]
}

resource "aws_security_group_rule" "alb_egress" {
  count = var.type == "application" ? 1 : 0

  description       = "Traffic to all"
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  security_group_id = aws_security_group.alb[0].id
  cidr_blocks       = ["0.0.0.0/0"]
}

# resource "aws_security_group_rule" "http_from_world_to_alb" {
#   count = var.alb_http_listener ? 1 : 0

#   description       = "Redirect HTTP to HTTPS"
#   type              = "ingress"
#   from_port         = 80
#   to_port           = 80
#   protocol          = "tcp"
#   security_group_id = aws_security_group.alb[0].id
#   cidr_blocks       = ["0.0.0.0/0"]
# }

# resource "aws_security_group_rule" "https_from_world_to_alb" {
#   count = var.internal ? 0 : 1

#   description       = "HTTPS ALB"
#   type              = "ingress"
#   from_port         = 443
#   to_port           = 443
#   protocol          = "tcp"
#   security_group_id = aws_security_group.alb[0].id
#   cidr_blocks       = ["0.0.0.0/0"]
# }

resource "aws_security_group_rule" "extra_rules_sg" {
  for_each                 = { for sg in var.alb_sg_extra_rules : sg.name => sg if var.type == "application"}
  description              = each.value.description
  type                     = each.value.type
  from_port                = each.value.from_port
  to_port                  = each.value.to_port
  protocol                 = each.value.protocol
  security_group_id        = aws_security_group.alb[0].id
  cidr_blocks              = [each.value.cidr_blocks]
  source_security_group_id = try(each.value.source_security_group_id, null)
}