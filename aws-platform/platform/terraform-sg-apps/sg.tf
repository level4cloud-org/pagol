resource "aws_security_group" "ecs_nodes" {
  name        = "ecs-${var.environment_name}-${var.name}"
  description = "SG for ECS ${var.name}"
  vpc_id      = var.vpc_id

  tags = {
    Name = "ecs-${var.environment_name}-${var.name}"
  }
  lifecycle {
    ignore_changes = [name]
  }
}

resource "aws_security_group_rule" "ecs_task_inbound" {
  count = length(var.allow_security_group_ids)

  type                     = "ingress"
  from_port                = var.port
  to_port                  = var.port
  protocol                 = var.protocol
  source_security_group_id = var.allow_security_group_ids[count.index]
  security_group_id        = aws_security_group.ecs_nodes.id
  description              = "Extra Traffic to Nodes"
}

resource "aws_security_group_rule" "ecs_task_sg_inbound" {
  type                     = "ingress"
  from_port                = var.port
  to_port                  = var.port
  protocol                 = var.protocol
  source_security_group_id = aws_security_group.ecs_nodes.id
  security_group_id        = aws_security_group.ecs_nodes.id
  description              = "Allow traffic in SG"
}

resource "aws_security_group_rule" "ecs_task_outbound" {
  count             = length(var.security_group_ecs_nodes_outbound_cidrs)
  description       = "Traffic to outbound cidr ${var.security_group_ecs_nodes_outbound_cidrs[count.index]}"
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  security_group_id = aws_security_group.ecs_nodes.id
  cidr_blocks       = [var.security_group_ecs_nodes_outbound_cidrs[count.index]]
}

resource "aws_security_group_rule" "ecs_task_outbound_s3" {
  description       = "Traffic to outbound S3"
  type              = "egress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  security_group_id = aws_security_group.ecs_nodes.id
  prefix_list_ids   = [data.aws_ec2_managed_prefix_list.s3.id]
}

resource "aws_security_group_rule" "all_from_alb_external" {
  count = var.alb_type == "EXTERNAL" ? 1 : 0

  description              = "from external ALB"
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  security_group_id        = aws_security_group.ecs_nodes.id
  source_security_group_id = data.aws_security_group.alb_external[0].id
}

resource "aws_security_group_rule" "all_from_alb_internal" {
  count = var.alb_type == "INTERNAL" ? 1 : 0

  description              = "from internal ALB"
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  security_group_id        = aws_security_group.ecs_nodes.id
  source_security_group_id = data.aws_security_group.alb_internal[0].id
}

resource "aws_security_group_rule" "all_from_alb_internal_restrict" {
  count = var.alb_type == "RESTRICT" ? 1 : 0

  description              = "from internal restrict ALB"
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  security_group_id        = aws_security_group.ecs_nodes.id
  source_security_group_id = data.aws_security_group.alb_internal_restrict[0].id
}
