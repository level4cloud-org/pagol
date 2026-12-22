data "aws_route53_zone" "selected" {
  count = var.validate_domain ? 1 : 0
  name = var.domain
}