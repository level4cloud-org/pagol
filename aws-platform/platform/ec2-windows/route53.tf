resource "aws_route53_record" "ec2_dns_name" {
  count = var.hostname_create ? 1 : 0

  zone_id = var.zone_id
  name    = var.hostname
  type    = "A"
  ttl     = "300"
  records = [aws_instance.ec2.private_ip]
}

resource "aws_route53_record" "ec2_dns_name_list" {
  for_each = { for k, v in var.hostname_list : v => v if length(var.hostname_list) > 0 && var.hostname_list_create}
  
  zone_id = var.zone_id
  name    = each.value
  type    = "A"
  ttl     = "300"
  records = [aws_instance.ec2.private_ip]
}