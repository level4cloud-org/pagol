resource "aws_lb" "apig" {
  count                            = length(local.workspace.vpc_links_rest) > 0 ? 1 : 0
  name_prefix                      = try(local.workspace.vpc_link_name_elb, "vpclnk")
  load_balancer_type               = "network"
  internal                         = true
  subnets                          = module.network[0].private_subnet_ids
  enable_cross_zone_load_balancing = true
  tags = {
    Name        = try(local.workspace.vpc_link_name_elb, "vpclnk")
    Environment = local.workspace.environment_name
  }
}

module "vpc_link_rest" {
  for_each    = { for linkrest in local.workspace.vpc_links_rest : linkrest.name => linkrest }
  source      = "./vpc-link/rest"
  name        = each.value.name
  description = each.value.description
  targets_alb = each.value.targets_alb
  nlb_arn     = aws_lb.apig[0].arn
  environment = local.workspace.environment_name
  vpc_id      = module.network[0].vpc_id
}


module "vpc_link_http" {
  for_each        = { for linkhttp in local.workspace.vpc_links_http : linkhttp.name => linkhttp }
  source          = "./vpc-link/http"
  name            = each.value.name
  description     = each.value.description
  vpc_id          = module.network[0].vpc_id
  cidr_blocks     = each.value.cidr_blocks
  security_groups = each.value.cidr_blocks
  environment     = local.workspace.environment_name
  subnet_ids      = module.network[0].private_subnet_ids
  from_port       = each.value.from_port
  to_port         = each.value.to_port

}
