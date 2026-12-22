resource "aws_route53_record" "vpn" {
  zone_id = data.aws_route53_zone.hosted_zone.id
  name    = "pritunl.${var.domain_name}"
  type    = "CNAME"
  ttl     = 300
  records = [aws_lb.elb_vpn.dns_name]
}