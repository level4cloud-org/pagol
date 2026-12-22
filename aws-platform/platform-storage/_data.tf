data "aws_organizations_organization" "org" {}

# data "aws_organizations_organizational_units" "ou" {
#   parent_id = data.aws_organizations_organization.org.roots[0].id
# }


data "aws_security_groups" "ecs_nodes" {
  filter {
    name   = "group-name"
    values = ["ecs-*"]
  }
}

data "aws_vpc" "selected" {
  filter {
    name   = "tag:Name"
    values = ["${local.workspace["account_name"]}-VPC"]
  }
}


data "aws_subnet_ids" "private_memory_db" {
  vpc_id = data.aws_vpc.selected.id

  filter {
    name   = "tag:Scheme"
    values = ["secure"]
  }

  # filter {
  #   name   = "availability-zone"
  #   values = ["us-east-1c", "us-east-1d", "us-east-1b"]
  # }  

}

data "aws_subnet_ids" "private" {
  vpc_id = data.aws_vpc.selected.id

  filter {
    name   = "tag:Scheme"
    values = ["private"]
  }

  # filter {
  #   name   = "availability-zone"
  #   values = ["us-east-1c", "us-east-1d", "us-east-1b"]
  # }  

}


data "aws_subnet_ids" "public" {
  vpc_id = data.aws_vpc.selected.id

  filter {
    name   = "tag:Scheme"
    values = ["public"]
  }

  # filter {
  #   name   = "availability-zone"
  #   values = ["us-east-1c", "us-east-1d", "us-east-1b"]
  # }  

}


# data "aws_subnets" "secure" {  
#   filter {
#     name   = "vpc-id"
#     values = [ data.aws_vpc.selected.id]
#   }

#   filter {
#     name   = "tag:Scheme"
#     values = ["secure"]
#   }

# }

data "aws_subnet_ids" "secure" {
  vpc_id = data.aws_vpc.selected.id

  filter {
    name   = "tag:Scheme"
    values = ["secure"]
  }

  # filter {
  #   name   = "availability-zone"
  #   values = ["us-east-1c", "us-east-1d", "us-east-1b"]
  # }  

}