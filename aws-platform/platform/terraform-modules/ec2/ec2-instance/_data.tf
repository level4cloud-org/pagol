data "aws_route53_zone" "selected" {
  for_each = toset(var.hostnames)

  name         = regex("^[^.]+\\.(.*)", each.value)[0]
}
