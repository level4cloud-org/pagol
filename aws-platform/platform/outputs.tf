output "private_subnet_cidrs" {
  value       = try(module.network[0].private_subnet_cidrs, [])
  description = "The list of CIDR blocks assigned to the private subnets within the VPC."
}

output "public_subnet_cidrs" {
  value       = try(module.network[0].public_subnet_cidrs, [])
  description = "The list of CIDR blocks assigned to the public subnets within the VPC"
}

output "secure_subnet_cidrs" {
  value       = try(module.network[0].secure_subnet_cidrs, [])
  description = "The list of CIDR blocks assigned to the secure subnets within the VPC."
}

output "private_subnet_ids" {
  value       = try(module.network[0].private_subnet_ids, [])
  description = "The list of IDs assigned to the private subnets within the VPC."
}

output "public_subnet_ids" {
  value       = try(module.network[0].public_subnet_ids, [])
  description = " The list of IDs assigned to the public subnets within the VPC."
}

output "secure_subnet_ids" {
  value       = try(module.network[0].secure_subnet_ids, [])
  description = "The list of IDs assigned to the secure subnets within the VPC."
}

output "vpc_id" {
  value       = try(module.network[0].vpc_id, [])
  description = "The ID of the Virtual Private Cloud (VPC)."
}

# output "public_zones_ids" {
#   value       = try(module.hosted_zones.public_zones_ids, [])
#   description = "The list of IDs assigned to the public hosted zones in Route 53."
# }

output "certificates_arn" {
  value       = merge({for k, v in module.acm_certificate: k => v.arn}, {for k, v in module.acm_certificate_global: k => v.arn})
  description = "Map of ACM Certificate ARNs."
}

output "dns_validation_records" {
  value       = merge({for k, v in module.acm_certificate: k => v.dns_validation_records}, {for k, v in module.acm_certificate_global: k => v.dns_validation_records})
  description = "Map of DNS validation records."
}

# output "public_zones_name_servers" {
#   value       = try(module.hosted_zones.public_zones_name_servers, {})
#   description = "The map of name servers assigned to the public hosted zones in Route 53."
# }

output "domains" {
  value       = { for domain, zone in aws_route53_zone.default : domain => zone.name_servers } #module.hosted_zones.domains
  description = "The list of domain names created."
}

# output "eip_public_ips" {
#   value       = module.network[0].nat_eip_public_ips
#   description = "The Public IPs of Elastic IPs."
# }

output "cidr_block" {
  value       = module.network[0].cidr_block
  description = "CIDR for VPC created"
}

output "cognito_user_pool_id" {
  value       = { for k, v in module.cognito_user_pool : k => v.id }
  description = "The IDs of the Cognito User Pools."
}

output "cognito_user_pool_client_ids" {
  value       = { for k, v in module.cognito_user_pool : k => v.client_ids}
  description = "The client IDs of the Cognito User Pools."
}

output "cognito_user_pool_client_secrets" {
  value       = { for k, v in module.cognito_user_pool : k => v.client_secrets }
  description = "The client secrets of the Cognito User Pools."
  sensitive   = true
}