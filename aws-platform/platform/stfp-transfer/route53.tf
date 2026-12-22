resource "aws_route53_record" "sftp_dns_name" {
  count = var.hostname_create ? 1 : 0

  zone_id = var.zone_id
  name    = var.hostname
  type    = "CNAME"
  ttl     = "300"
  records = [aws_transfer_server.server.endpoint]
}
