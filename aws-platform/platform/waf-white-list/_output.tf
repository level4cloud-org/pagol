output "waf_white_list" {
  value = aws_wafv2_web_acl.white_list.arn
}