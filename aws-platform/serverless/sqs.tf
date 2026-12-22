resource "aws_sqs_queue" "terraform_queue" {
  for_each = { for sqs in try(local.workspace.sqs, []) : sqs.name => sqs }

  name                      = each.value.name
  delay_seconds             = try(each.value.delay_seconds, 90)
  max_message_size          = try(each.value.max_message_size, 2048)
  message_retention_seconds = try(each.value.message_retention_seconds, 86400)
  receive_wait_time_seconds = try(each.value.receive_wait_time_seconds, 10)
  
}