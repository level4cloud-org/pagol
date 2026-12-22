data "aws_network_acls" "secure" {
  vpc_id = var.vpc_id

  tags = {
    Scheme = "secure"
  }
}
data "aws_network_acls" "private" {
  vpc_id = var.vpc_id

  tags = {
    Scheme = "private"
  }
}

data "aws_network_acls" "public" {
  vpc_id = var.vpc_id

  tags = {
    Scheme = "public"
  }
}

data "aws_route_tables" "secure" {
  vpc_id = var.vpc_id

  tags = {
    Scheme = "secure"
  }
}

data "aws_route_tables" "private" {
  vpc_id = var.vpc_id

  tags = {
    Scheme = "private"
  }
}

data "aws_route_tables" "public" {
  vpc_id = var.vpc_id

  tags = {
    Scheme = "public"
  }
}


data "aws_ec2_transit_gateway" "tgw" {

  filter {
    name   = "options.amazon-side-asn"
    values = ["64532"]
  }
}
