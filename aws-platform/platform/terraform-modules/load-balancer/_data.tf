data "aws_route53_zone" "lb_hostname" {
  for_each = toset(var.hostnames)
  name     = regex("^[^.]+\\.(.*)$", each.value)[0]
}