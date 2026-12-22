output "id" {
  description = "Map of IDs of the launch templates. Launch template name is used as the key."
  value       = { for k, v in aws_launch_template.default: k => v.id }
}

output "default_version" {
  description = "Map of default version of the launch templates. Launch template name is used as the key."
  value       = { for k, v in aws_launch_template.default: k => v.default_version }
}