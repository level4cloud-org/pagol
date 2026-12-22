output "arn" {
  description = "The Amazon Resource Name (ARN) of the ACM certificate."
  value       = aws_acm_certificate.cert.arn
}

output "id" {
  description = "The ID of the ACM certificate"
  value       = aws_acm_certificate.cert.id
}

output "dns_validation_records" {
  description = "A list of maps representing the domain validation options for the ACM certificate. Each map contains details such as domain name, resource record name, resource record type, and resource record value."
  value       = aws_acm_certificate.cert.domain_validation_options
}