resource "aws_route53_record" "hostname" {
  for_each = { for asg in var.asg : asg.name => asg if try(asg.hostname_create, false) }

  zone_id = data.aws_route53_zone.selected[each.key].zone_id
  name    = each.value.hostname
  type    = "CNAME"
  ttl     = "300"
  records = [aws_lb.asg[0].dns_name]
}
