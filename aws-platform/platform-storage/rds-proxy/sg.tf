resource "aws_security_group" "rds_proxy" {
  name        = "${var.name}-sg"
  description = "SG for RDS Proxy"
  vpc_id      = var.vpc_id
}

resource "aws_security_group_rule" "rds_db_proxy_inbound_vpn" {
  type              = "ingress"
  from_port         = var.port
  to_port           = var.port
  protocol          = "tcp"
  cidr_blocks       = var.cidr_blocks
  security_group_id = aws_security_group.rds_proxy.id
  description       = "VPN Access"
}

resource "aws_security_group_rule" "rds_db_proxy_inbound" {
  for_each                 = toset(var.allow_security_groups)
  type                     = "ingress"
  from_port                = var.port
  to_port                  = var.port
  protocol                 = "tcp"
  source_security_group_id = each.value
  security_group_id        = aws_security_group.rds_proxy.id
  description              = "-"
}

resource "aws_security_group_rule" "proxy_to_db" {
  for_each                 = var.target_db_security_groups
  type                     = "ingress"
  from_port                = var.port
  to_port                  = var.port
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.rds_proxy.id
  security_group_id        = each.value
  description              = "From DB Proxy"
}

resource "aws_security_group_rule" "egress_rule" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  security_group_id = aws_security_group.rds_proxy.id
  cidr_blocks       = ["0.0.0.0/0"]
}