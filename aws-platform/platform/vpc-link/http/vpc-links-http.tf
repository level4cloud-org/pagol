resource "aws_security_group" "vpclink_http" {
  name        = var.name
  description = var.description
  vpc_id      = var.vpc_id

  dynamic "egress" {
    for_each = var.cidr_blocks
    content {
      from_port       = var.from_port
      to_port         = var.to_port
      cidr_blocks     = egress.value.cidr_blocks
    }
  }

  dynamic "egress" {
    for_each = var.security_groups
    content {
      from_port       = var.from_port
      to_port         = var.to_port
      security_groups = var.security_groups
    }
  }

  tags = {
    Name        = "${var.name}-sg"
    Environment = var.environment
  }
}

resource "aws_apigatewayv2_vpc_link" "http" {
  name               = var.name
  security_group_ids = [aws_security_group.vpclink_http.id]
  subnet_ids         = var.subnet_ids

  tags = {
    Name        = var.name
    Environment = var.environment
  }
}
