output "security_group_id" {
  description = "VPN Security Group ID"
  value       = aws_security_group.vpn.id
}