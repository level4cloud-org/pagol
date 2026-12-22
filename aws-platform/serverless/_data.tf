data "aws_vpc" "selected" {
  filter {
    name   = "tag:Name"
    values = ["${local.workspace.network_name}-VPC"]
  }
}

data "aws_subnets" "public" {
  filter {
    name = "vpc-id"
    values = [data.aws_vpc.selected.id]
  }

  tags = {
    Scheme = "public"
  }
}

data "aws_subnets" "private" {
  filter {
    name = "vpc-id"
    values = [data.aws_vpc.selected.id]
  }

  tags = {
    Scheme = "private"
  }
}

data "aws_subnets" "secure" {
  filter {
    name = "vpc-id"
    values = [data.aws_vpc.selected.id]
  }

  tags = {
    Scheme = "secure"
  }
}
