# resource "aws_security_group" "emr_master" {
#   name        = "${var.name}-emr-master-sg"
#   description = var.description
#   vpc_id      = var.vpc_id

#   tags = {
#     Name        = "${var.name}-emr-master-sg"
#     EMRRole     = "Master"
#     Environment = var.environment
#   }

#   # lifecycle {
#   #   ignore_changes = [ingress, egress]
#   # }

# }

# resource "aws_security_group_rule" "ingress_self_master" {
#   type              = "ingress"
#   self              = true
#   from_port         = 0
#   to_port           = 0
#   protocol          = "-1"
#   security_group_id = aws_security_group.emr_master.id
# }

# resource "aws_security_group_rule" "ingress_master_slave" {
#   type                     = "ingress"
#   from_port                = 0
#   to_port                  = 0
#   protocol                 = "-1"
#   security_group_id        = aws_security_group.emr_master.id
#   source_security_group_id = aws_security_group.emr_slave.id
# }


# resource "aws_security_group_rule" "ingress_master_service" {
#   type                     = "ingress"
#   from_port                = 8443
#   to_port                  = 8443
#   protocol                 = "tcp"
#   security_group_id        = aws_security_group.emr_master.id
#   source_security_group_id = aws_security_group.emr_service.id
# }


# resource "aws_security_group_rule" "egress_master" {
#   type              = "egress"
#   description       = "Allow all egress traffic"
#   from_port         = 0
#   to_port           = 0
#   protocol          = "-1"
#   cidr_blocks       = ["0.0.0.0/0"]
#   ipv6_cidr_blocks  = ["::/0"]
#   security_group_id = aws_security_group.emr_master.id
# }



# resource "aws_security_group" "emr_slave" {
#   name                   = "${var.name}-emr-slave-sg"
#   description            = var.description
#   vpc_id                 = var.vpc_id
  

#   tags = {
#     Name        = "${var.name}-emr-slave-sg"
#     EMRRole     = "Slave"
#     Environment = var.environment
#   }

#   # lifecycle {
#   #   ignore_changes = [ingress, egress]
#   # }

# }

# resource "aws_security_group_rule" "ingress_self_slave" {
#   type              = "ingress"
#   self              = true
#   from_port         = 0
#   to_port           = 0
#   protocol          = "-1"
#   security_group_id = aws_security_group.emr_slave.id
# }

# resource "aws_security_group_rule" "ingress_slave_service" {
#   type                     = "ingress"
#   from_port                = 8443
#   to_port                  = 8443
#   protocol                 = "tcp"
#   security_group_id        = aws_security_group.emr_slave.id
#   source_security_group_id = aws_security_group.emr_service.id
# }

# resource "aws_security_group_rule" "ingress_slave_master" {
#   type                     = "ingress"
#   from_port                = 0
#   to_port                  = 0
#   protocol                 = "-1"
#   security_group_id        = aws_security_group.emr_slave.id
#   source_security_group_id = aws_security_group.emr_master.id
# }

# resource "aws_security_group_rule" "egress_slave" {
#   type              = "egress"
#   description       = "Allow all egress traffic"
#   from_port         = 0
#   to_port           = 0
#   protocol          = "-1"
#   cidr_blocks       = ["0.0.0.0/0"]
#   ipv6_cidr_blocks  = ["::/0"]
#   security_group_id = aws_security_group.emr_slave.id
# }

# resource "aws_security_group" "emr_service" {
#   name                   = "${var.name}-emr-service-sg"
#   description            = var.description
#   vpc_id                 = var.vpc_id
#   egress {
#     description      = "Allow all egress traffic"
#     from_port        = 0
#     to_port          = 0
#     protocol         = "-1"
#     cidr_blocks      = ["0.0.0.0/0"]
#     ipv6_cidr_blocks = ["::/0"]
#   }


#   tags = {
#     Name        = "${var.name}-emr-service-sg"
#     EMRRole     = "Slave"
#     Environment = var.environment
#   }

#   lifecycle {
#     ignore_changes = [ingress, egress]
#   }

# }


# resource "aws_security_group_rule" "ingress_service_master" {
#   type                     = "ingress"
#   from_port                = 9443
#   to_port                  = 9443
#   protocol                 = "tcp"
#   security_group_id        = aws_security_group.emr_service.id
#   source_security_group_id = aws_security_group.emr_master.id
# }

# resource "aws_security_group_rule" "egress_service_master" {
#   type                     = "egress"
#   from_port                = 8443
#   to_port                  = 8443
#   protocol                 = "tcp"
#   security_group_id        = aws_security_group.emr_service.id
#   source_security_group_id = aws_security_group.emr_master.id
# }

# resource "aws_security_group_rule" "egress_service_slave" {
#   type                     = "egress"
#   from_port                = 8443
#   to_port                  = 8443
#   protocol                 = "tcp"
#   security_group_id        = aws_security_group.emr_service.id
#   source_security_group_id = aws_security_group.emr_slave.id
# }
