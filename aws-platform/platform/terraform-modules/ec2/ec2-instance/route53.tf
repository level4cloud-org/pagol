resource "aws_route53_record" "hostnames" {
  for_each = toset(var.hostnames)

  zone_id = data.aws_route53_zone.selected[each.value].zone_id
  name    = each.value
  type    = "A"
  ttl     = "300"
  records = [aws_instance.this[0].private_ip]
}
