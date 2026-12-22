resource "aws_security_group" "sftp" {
  name        = "${var.name}-sg"
  description = "SG for SFTP"
  vpc_id      = var.vpc_id
}

# resource "aws_security_group_rule" "sftp_inbound_rule" {
#   for_each                 = toset(var.allow_security_groups)
#   type                     = "ingress"
#   from_port                = var.port
#   to_port                  = var.port
#   protocol                 = "tcp"
#   source_security_group_id = each.value
#   security_group_id        = aws_security_group.rds_proxy.id
#   description              = "-"
# }

resource "aws_security_group_rule" "sftp_egress_rule" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  security_group_id = aws_security_group.sftp.id
  cidr_blocks       = ["0.0.0.0/0"]
}