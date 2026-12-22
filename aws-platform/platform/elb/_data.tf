data "aws_acm_certificate" "alb" {
  for_each = { for listener in var.listeners : listener.certificate_domain => listener... if var.type == "application" }
  domain   = each.value[0].certificate_domain
}
