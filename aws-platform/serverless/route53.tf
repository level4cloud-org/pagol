module "route53" {
  for_each      = { for route53 in local.workspace.route53 : route53.name => route53 if length(local.workspace.route53) > 0}
  source        = "./route53"

  hosted_zone   = each.value.hosted_zone
  private_zone  = try(each.value.private_zone, false)

  name          = each.value.name
  type          = each.value.type
  ttl           = try(each.value.ttl, "300")
  records       = each.value.records
}
