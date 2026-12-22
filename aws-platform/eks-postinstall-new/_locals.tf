locals {
  node_type_app = local.configuration.default_node_architecture == "x86" ? "generalx86" : "general"

  node_type_monitoring = local.configuration.default_node_architecture == "x86" ? "monitoringx86" : "monitoring"

  k8s_s3_kms_key = (
    local.configuration.buckets_default_configuration.use_custom_kms ? 
      local.configuration.buckets_default_configuration.kms_key_arn : module.kms.s3_key_arn
  )
    
  default_domain = local.configuration.use_default_domain ? data.terraform_remote_state.stack["platform"].outputs.domains[0] : try(local.configuration.custom_domain, "")
}