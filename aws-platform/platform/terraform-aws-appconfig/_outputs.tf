# Application
output "application_arn" {
  description = "The Amazon Resource Name (ARN) of the AppConfig Application"
  value       = try(aws_appconfig_application.default[0].arn, "")
}

output "application_id" {
  description = "The AppConfig application ID"
  value       = try(aws_appconfig_application.default[0].id, "")
}

# Environments
output "environments" {
  description = "The AppConfig environments"
  value       = aws_appconfig_environment.default
}

# Configuration profile
output "configuration_profile_arn" {
  description = "The Amazon Resource Name (ARN) of the AppConfig Configuration Profile"
  value       = try(aws_appconfig_configuration_profile.default[0].arn, "")
}

output "configuration_profile_configuration_profile_id" {
  description = "The configuration profile ID"
  value       = try(aws_appconfig_configuration_profile.default[0].configuration_profile_id, "")
}

output "configuration_profile_id" {
  description = "The AppConfig configuration profile ID and application ID separated by a colon (:)"
  value       = try(aws_appconfig_configuration_profile.default[0].id, "")
}
