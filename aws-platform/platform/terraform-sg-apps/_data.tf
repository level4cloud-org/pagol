data "aws_region" "current" {}

data "aws_ec2_managed_prefix_list" "s3" {
  name = "com.amazonaws.${data.aws_region.current.name}.s3"
}

data "aws_security_group" "alb_external" {
  count = var.alb_type == "EXTERNAL" ? 1 : 0
  name  = "ecs-${var.cluster_name}-lb"
}

data "aws_security_group" "alb_internal" {
  count = var.alb_type == "INTERNAL" ? 1 : 0
  name  = "ecs-${var.cluster_name}-lb-internal"
}

data "aws_security_group" "alb_internal_restrict" {
  count = var.alb_type == "RESTRICT" ? 1 : 0
  name  = "ecs-${var.cluster_name}-lb-internal-restrict"
}