resource "aws_security_group" "custom" {
  name        = "${var.name}-sg-${var.environment_name}"
  description = var.description
  vpc_id      = var.vpc_id

  lifecycle {
    create_before_destroy = true
  }
  
  
  tags = try(merge({
      Name = "${var.name}-sg-${var.environment_name}",
      Terraform = true
  }, var.tags), null)
}

resource "aws_security_group_rule" "custom" {
  for_each                 = { for rule in var.rules : rule.name => rule }
  description              = try(each.value.description, null)
  type                     = try(each.value.type, "ingress")
  from_port                = each.value.from_port
  to_port                  = each.value.to_port
  protocol                 = each.value.protocol
  security_group_id        = aws_security_group.custom.id
  cidr_blocks              = try(each.value.cidr_blocks, [])
  source_security_group_id = try(each.value.source_security_group_id, null)
}

resource "aws_security_group_rule" "egress_rule" {
  description       = "Traffic to all"
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  security_group_id = aws_security_group.custom.id
  cidr_blocks       = ["0.0.0.0/0"]
}
