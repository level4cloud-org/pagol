resource "aws_kms_key" "dynamodb" {
  count               = length(local.workspace.dynamodb) > 0 ? 1 : 0
  description         = "KMS for DYNAMODB"
  enable_key_rotation = true
}

resource "aws_kms_alias" "dynamodb" {
  count         = length(local.workspace.dynamodb) > 0 ? 1 : 0
  target_key_id = aws_kms_key.dynamodb[0].arn
  name          = "alias/dynamodb"
}

module "dynamodb" {
  for_each               = { for dynamodb in try(local.workspace.dynamodb, []) : dynamodb.name => dynamodb }
  source                 = "./dynamodb"
  name                   = each.value.name
  billing_mode           = each.value.billing_mode
  read_capacity          = try(each.value.read_capacity, null)
  write_capacity         = try(each.value.write_capacity, null)
  hash_key               = try(each.value.hash_key, null)
  range_key              = try(each.value.range_key, null)
  attribute              = each.value.attribute
  replica                = try(each.value.replica, [])
  environment            = local.workspace.environment_name
  kms_key_arn            = aws_kms_key.dynamodb[0].arn
  point_in_time_recovery = try(each.value.point_in_time_recovery, false)
  autoscale              = each.value.autoscale
  ttl                    = try(each.value.ttl, false)
}


