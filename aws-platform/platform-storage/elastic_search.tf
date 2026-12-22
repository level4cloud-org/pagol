resource "aws_kms_key" "es_key" {
  count = length(local.workspace.opensearch) > 0 ? 1 : 0
  enable_key_rotation = true
}

resource "aws_kms_alias" "es_alias" {
  count = length(local.workspace.opensearch) > 0 ? 1 : 0
  name          = "alias/opensearchs"
  target_key_id = aws_kms_key.es_key[0].key_id
}

resource "aws_iam_service_linked_role" "es" {
  count = length(local.workspace.opensearch) > 0 ? 1 : 0
  aws_service_name = "es.amazonaws.com"
}


module "opensearch" {
  source   = "./terraform-aws-opensearch"
  for_each = { for opensearch in try(local.workspace.opensearch, []) : opensearch.name => opensearch }

  name       = format("%s-%s", local.workspace.environment_name, try(each.value.domain, ""))
  es_version = try(each.value.version, "OpenSearch_1.0")

  username = each.value.username

  dynamic_zone_awareness_config = try(each.value.zone_awareness_config, [])
  az_count                      = try(each.value.az_count, 1)

  zone_awareness_enabled = try(each.value.zone_awareness_enabled, false)
  encrypt                = try(each.value.encrypt, false)

  instance_type  = try(each.value.instance_type, "t3.small.elasticsearch")
  instance_count = try(each.value.instance_count, 1)

  dedicated_master_count   = try(each.value.dedicated_master_count, "")
  dedicated_master_enabled = try(each.value.dedicated_master_enabled, false)
  dedicated_master_type    = try(each.value.dedicated_master_type, false)

  log_publishing_options = try(each.value.log_publishing_options, [])

  auto_tune_config = try(each.value.auto_tune_config, [])

  override_main_response_version = try(each.value.override_main_response_version, true)

  ebs_iops           = try(each.value.ebs_iops, "")
  ebs_enabled = try(each.value.ebs_enabled, true)
  volume_size = try(each.value.volume_size, 100)
  volume_type = try(each.value.volume_type, "gp3")

  vpc_id     = data.aws_vpc.selected.id
  subnet_ids = data.aws_subnet_ids.private

  public_access = try(each.value.public_access, false)

  allow_security_group_ids = try(each.value.allow_security_group_ids, [])
  allow_cidrs              = try(each.value.allow_cidrs, [])

  depends_on = [aws_iam_service_linked_role.es]

  kms = aws_kms_key.es_key[0].key_id

}
