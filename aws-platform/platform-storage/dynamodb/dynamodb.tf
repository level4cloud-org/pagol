resource "aws_dynamodb_table" "db" {
  name            = var.name
  billing_mode    = var.billing_mode
  read_capacity   = var.read_capacity
  write_capacity  = var.write_capacity
  hash_key        = var.hash_key
  range_key       = var.range_key

  server_side_encryption {
    enabled = true
    kms_key_arn = var.kms_key_arn
  }


  dynamic "ttl" {
    for_each = var.ttl == true ? [1] : []
    content {
      attribute_name = "TimeToExist"
      enabled        = true
    }
  }

  dynamic "attribute" {
    for_each = var.attribute
    content {
      name = attribute.value.name
      type = attribute.value.type
    }
  }

  dynamic "replica" {
    for_each = var.replica
    content {
      region_name = replica.value.region_name
    }
  }

  point_in_time_recovery {
    enabled = var.point_in_time_recovery
  }

  tags = {
      Name: var.name
      Environment: var.environment
  }
}

resource "aws_appautoscaling_target" "dynamodb_read_target" {
    count = var.autoscale.enabled ? 1 : 0
    max_capacity       = var.autoscale.max
    min_capacity       = var.autoscale.min
    resource_id        = "table/${aws_dynamodb_table.db.name}"
    scalable_dimension = "dynamodb:table:ReadCapacityUnits"
    service_namespace  = "dynamodb"
}

resource "aws_appautoscaling_policy" "dynamodb_read_policy" {
    count = var.autoscale.enabled ? 1 : 0
    name               = "dynamodb-read-capacity-utilization-${aws_appautoscaling_target.dynamodb_read_target[0].resource_id}"
    policy_type        = "TargetTrackingScaling"
    resource_id        = "${aws_appautoscaling_target.dynamodb_read_target[0].resource_id}"
    scalable_dimension = "${aws_appautoscaling_target.dynamodb_read_target[0].scalable_dimension}"
    service_namespace  = "${aws_appautoscaling_target.dynamodb_read_target[0].service_namespace}"

    target_tracking_scaling_policy_configuration {
        predefined_metric_specification {
            predefined_metric_type = "DynamoDBReadCapacityUtilization"
        }
        target_value = var.autoscale.target
    }
}

resource "aws_appautoscaling_target" "dynamodb_write_target" {
    count = var.autoscale.enabled ? 1 : 0
    max_capacity       = var.autoscale.max
    min_capacity       = var.autoscale.min
    resource_id        = "table/${aws_dynamodb_table.db.name}"
    scalable_dimension = "dynamodb:table:WriteCapacityUnits"
    service_namespace  = "dynamodb"
}

resource "aws_appautoscaling_policy" "dynamodb_write_policy" {
    count = var.autoscale.enabled ? 1 : 0
    name               = "dynamodb-write-capacity-utilization-${aws_appautoscaling_target.dynamodb_write_target[0].resource_id}"
    policy_type        = "TargetTrackingScaling"
    resource_id        = "${aws_appautoscaling_target.dynamodb_write_target[0].resource_id}"
    scalable_dimension = "${aws_appautoscaling_target.dynamodb_write_target[0].scalable_dimension}"
    service_namespace  = "${aws_appautoscaling_target.dynamodb_write_target[0].service_namespace}"

    target_tracking_scaling_policy_configuration {
        predefined_metric_specification {
            predefined_metric_type = "DynamoDBWriteCapacityUtilization"
        }
        target_value = var.autoscale.target
    }
}