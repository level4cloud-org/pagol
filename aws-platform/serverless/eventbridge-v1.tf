resource "aws_cloudwatch_event_bus" "pix_event_bus" {
  for_each = { for event_bridge in try(local.workspace.event_bridge, []) : event_bridge.name => event_bridge } 
  name        = "${each.value.name}-bus"
}

resource "aws_cloudwatch_event_rule" "pix_rule" {
  for_each = { for event_bridge in try(local.workspace.event_bridge, []) : event_bridge.name => event_bridge } 
  name        = each.value.name
  event_bus_name = "${each.value.name}-bus"
  description = "EventBridge rule for API Gateway events"
  event_pattern = jsonencode({
    source      = each.value.source,
  })
}

resource "aws_cloudwatch_event_target" "pix_target" {
  for_each = { for event_bridge in try(local.workspace.event_bridge, []) : event_bridge.name => event_bridge } 
  rule      = each.value.name
  #target_id = "sqs-target"
  arn       = each.value.sqs_arn
  event_bus_name = "${each.value.name}-bus"
  dead_letter_config {
    arn = each.value.dead_letter_config
  }
}