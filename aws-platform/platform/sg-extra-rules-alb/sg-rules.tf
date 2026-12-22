####Extra SG Rules ALB External/Internal
resource "aws_security_group_rule" "extra_rules_sg" {
  for_each                 = { for sg in var.ecs_cluster.alb_sg_extra_rules : sg.name => sg }
  description              = each.value.description
  type                     = each.value.type
  from_port                = each.value.from_port
  to_port                  = each.value.to_port
  protocol                 = each.value.protocol
  security_group_id        = var.security_group_id
  cidr_blocks              = [each.value.cidr_blocks]
  source_security_group_id = try(each.value.source_security_group_id, null)
}