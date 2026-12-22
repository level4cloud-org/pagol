data "aws_region" "current" {}

data "aws_ami" "amzn" {
  most_recent = true

  filter {
    name   = "name"
    values = ["${var.distro}-English-Full-Base-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["amazon"]
}

data "aws_subnet" "private_subnets" {
  count = length(var.private_subnet_ids)
  id    = var.private_subnet_ids[count.index]
}

data "aws_caller_identity" "current" {}

data "aws_kms_key" "ebs" {
  key_id = "alias/aws/ebs"
}

data "aws_route53_zone" "selected" {
  for_each = { for asg in var.asg : asg.name => asg if try(asg.hostname_create, false) }

  name         = each.value.hosted_zone
  private_zone = try(each.value.hosted_zone_is_internal, false)
}
