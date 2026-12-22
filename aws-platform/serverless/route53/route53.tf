data "aws_route53_zone" "selected" {
  name         = var.hosted_zone
  private_zone = var.private_zone
}

resource "aws_route53_record" "hostnames" {
  zone_id = data.aws_route53_zone.selected.zone_id
  name    = var.name
  type    = var.type
  ttl     = "300"
  records = var.records
}
