resource "aws_opensearch_domain" "es" {
  domain_name    = var.name
  engine_version = var.es_version

  cluster_config {
    instance_type          = var.instance_type
    zone_awareness_enabled = var.zone_awareness_enabled
    instance_count         = var.instance_count

    dedicated_master_count   = var.dedicated_master_enabled ? var.dedicated_master_count : null
    dedicated_master_enabled = var.dedicated_master_enabled
    dedicated_master_type    = var.dedicated_master_enabled ? var.dedicated_master_type : null

    dynamic "zone_awareness_config" {
      for_each = var.dynamic_zone_awareness_config
      iterator = zone_awareness
      content {
        availability_zone_count = try(zone_awareness.value.availability_zone_count, 2)
      }
    }
  }

  advanced_options = {
    "override_main_response_version" = var.override_main_response_version
  }



  advanced_security_options {
    enabled = true
    #anonymous_auth_enabled         = false
    internal_user_database_enabled = true
    master_user_options {
      master_user_name     = var.username
      master_user_password = random_password.opensearch_password.result
    }
  }

  domain_endpoint_options {
    enforce_https       = true
    tls_security_policy = "Policy-Min-TLS-1-2-2019-07"
  }

  node_to_node_encryption {
    enabled = true
  }
  //var.public_access
  dynamic "vpc_options" {
    for_each  = var.public_access ? [] : ["1"]
    content {
      subnet_ids         = var.zone_awareness_enabled ? slice(sort(var.subnet_ids), 0, var.az_count) : [element(sort(var.subnet_ids), 0)]
      security_group_ids = [aws_security_group.es[0].id]
    }
  }

  ebs_options {
    ebs_enabled = var.ebs_enabled
    volume_size = var.volume_size
    volume_type = var.volume_type
    iops    =  try(var.ebs_iops, null)
  }

  dynamic "auto_tune_options" {
    for_each = var.auto_tune_config
    iterator = config
    content {
      desired_state = "ENABLED"
      rollback_on_disable = "NO_ROLLBACK"
      maintenance_schedule {
        start_at                       = config.value.auto_tune_start_at #"2022-11-29T01:00:00.00Z"
        cron_expression_for_recurrence = config.value.auto_tune_cron     #"0 1 * * *"   

        duration {
          value = config.value.auto_tune_duration_days #"2"
          unit  = "HOURS"
        }

      }
    }

  }

  dynamic log_publishing_options {
    for_each = var.log_publishing_options
    content {
      cloudwatch_log_group_arn = resource.aws_cloudwatch_log_group.elastic_search_log_group[log_publishing_options.value.name].arn
      log_type                 = log_publishing_options.value.log_type
    }
  }


  encrypt_at_rest {
    enabled    = true
    kms_key_id = var.kms
  }

  access_policies = <<CONFIG
{
  "Version": "2012-10-17",
  "Statement": [
      {
          "Action": "es:*",
          "Principal": "*",
          "Effect": "Allow",
          "Resource": "arn:aws:es:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:domain/${var.name}/*"
      }
  ]
}
CONFIG


}


