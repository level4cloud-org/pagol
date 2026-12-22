data "aws_route53_zone" "hosted_zones" {
  for_each = { for domain in var.domains : domain.name => domain if var.create_dns_record}
  name     = regex("^[^.]+\\.(.*)$", each.value.name)[0]
}