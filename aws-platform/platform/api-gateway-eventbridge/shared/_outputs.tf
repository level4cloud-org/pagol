output "hml_sns_hub" {
  value       = aws_sns_topic.hml_event_sns.arn
  description = "HML event-hub SNS Topic"
}

output "prod_sns_hub" {
  value       = aws_sns_topic.prod_event_sns.arn
  description = "PROD event-hub SNS Topic"
}

output "dev_sns_hub" {
  value       = aws_sns_topic.dev_event_sns.arn
  description = "DEV event-hub SNS Topic"
}