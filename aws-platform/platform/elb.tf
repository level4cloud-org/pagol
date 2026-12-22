module "elb" {
  for_each = { for elb in try(local.workspace.elb, []) : (elb.internal == true ? "internal-${elb.name}" : elb.name) => elb }
  source   = "./elb"

  name                       = each.value.name 
  environment                = each.value.environment
  vpc_id                     = module.network[0].vpc_id
  type                       = each.value.type
  internal                   = try(each.value.internal, "")
  target_groups              = try(each.value.target_groups, [])
  stickiness_enabled         = try(each.value.stickiness_enabled, false)
  stickiness_type            = try(each.value.stickiness_type, "lb_cookie")
  stickiness_duration        = try(each.value.stickiness_duration, 86400)

  zone_id                   = try(aws_route53_zone.default[each.value.hosted_zone].zone_id,"")
  hostname_create           = try(each.value.hostname_create, false)
  
  instances                  = try(each.value.instances, [])
  subnets                    = try(each.value.fixed_ip, false) ? null : each.value.internal ? module.network[0].private_subnet_ids : module.network[0].public_subnet_ids
  subnet_mapping             = try(each.value.fixed_ip, false) ? module.network[0].public_subnet_ids : []
  enable_deletion_protection = try(each.value.enable_deletion_protection, false)
  listeners                  = try(each.value.listeners, [])
  rules                      = try(each.value.rules, [])
  alb_sg_extra_rules         = try(each.value.alb_sg_extra_rules, [])
  alb_http_listener          = try(each.value.alb_http_listener, true)
  # certificate_arn = can(each.value.certificate) ? module.acm_certificate[each.value.certificate].arn : try(each.value.certificate_arn, "")
}
