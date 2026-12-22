module "auth_map" {
  source = "./terraform-modules/auth-map"

  auth_map = data.terraform_remote_state.stack["app-eks"].outputs.aws_auth_configmap_data
}


module "kms" {
  source = "./terraform-modules/kms"

  cluster_name      = data.terraform_remote_state.stack["app-eks"].outputs.cluster_name
  eks_workers_role  = data.terraform_remote_state.stack["app-eks"].outputs.cluster_nodes_role_id
  create_kms_for_s3 = !local.configuration.buckets_default_configuration.use_custom_kms
}

module "argocd" {
  count  = local.configuration.apps.argocd.enabled ? 1 : 0
  source = "./terraform-modules/argocd"

  argocd_version          = local.configuration.apps.argocd.argocd_version
  argo_rollouts_version   = local.configuration.apps.argocd.argo_rollouts_version
  argocd_helm_file        = local.inputs.helm.argocd
  argocd_manifest_file    = local.inputs.manifests.argocd
  argo_rollouts_helm_file = local.inputs.helm.argo_rollouts
  node_type_app           = local.node_type_app
  ingress_type            = local.configuration.apps.argocd.ingress_type
  domain                  = local.default_domain
  elb_controller_enabled  = local.configuration.apps.elb_controller.enabled
  subdomain               = try(local.configuration.apps.argocd.subdomain, "argocd")

  depends_on = [ module.elb_controller ]
}

module "autoscale" {
  source = "./terraform-modules/autoscale"
  
  helm_file              = local.inputs.helm.autoscale
  autoscale_version      = local.configuration.apps.autoscale.version
  cluster_name           = data.terraform_remote_state.stack["app-eks"].outputs.cluster_name
  region                 = local.configuration.aws_region
  account_id             = data.aws_caller_identity.current.account_id
  cluster_oidc_client_id = data.terraform_remote_state.stack["app-eks"].outputs.cluster_oidc_provider
}

module "elb_controller" {
  count  = local.configuration.apps.elb_controller.enabled ? 1 : 0
  source = "./terraform-modules/elb-controller"
  
  controller_version     = local.configuration.apps.elb_controller.version
  helm_file              = local.inputs.helm.elb_controller
  int_alb_manifest_file  = local.inputs.manifests.internal_alb
  ext_alb_manifest_file  = local.inputs.manifests.external_alb
  domain                 = local.default_domain
  cluster_name           = data.terraform_remote_state.stack["app-eks"].outputs.cluster_name
  vpc_id                 = data.terraform_remote_state.stack["platform"].outputs.vpc_id
  account_id             = data.aws_caller_identity.current.account_id
  cluster_oidc_client_id = data.terraform_remote_state.stack["app-eks"].outputs.cluster_oidc_provider
  external_subdomain     = try(local.configuration.apps.elb_controller.external_subdomain, "external")
  internal_subdomain     = try(local.configuration.apps.elb_controller.internal_subdomain, "internal")
}

module "cert_manager" {
  count  = local.configuration.apps.cert_manager.enabled ? 1 : 0
  source = "./terraform-modules/cert-manager"
  
  helm_file             = local.inputs.helm.cert_manager
  cert_manager_version  = local.configuration.apps.cert_manager.version
}

module "dapr" {
  count  = local.configuration.apps.dapr.enabled ? 1 : 0
  source = "./terraform-modules/dapr"
  
  dapr_version  = local.configuration.apps.dapr.version
}

module "ebs" {
  source = "./terraform-modules/ebs"

  kms_key_arn = module.kms.storage_key_arn
}

module "efs" {
  source = "./terraform-modules/efs"

  cluster_name                    = data.terraform_remote_state.stack["app-eks"].outputs.cluster_name
  helm_file                       = local.inputs.helm.efs 
  account_id                      = data.aws_caller_identity.current.account_id
  cluster_oidc_client_id          = data.terraform_remote_state.stack["app-eks"].outputs.cluster_oidc_provider
  storage_key_arn                 = module.kms.storage_key_arn
  subnet_ids                      = data.terraform_remote_state.stack["platform"].outputs.secure_subnet_ids
  efs_version                     = local.configuration.apps.efs.version
  throughput_mode                 = try(local.configuration.apps.efs.throughput_mode, "bursting")
  provisioned_throughput_in_mibps = local.configuration.apps.efs.throughput_mode == "provisioned" ? local.configuration.apps.efs.provisioned_throughput_in_mibps : null
  vpc_id                          = data.terraform_remote_state.stack["platform"].outputs.vpc_id
  cluster_nodes_security_group_id = data.terraform_remote_state.stack["app-eks"].outputs.cluster_nodes_security_group_id
  tags                            = try(local.configuration.tags, {})
}

module "external_dns" {
  count  = local.configuration.apps.external_dns.enabled ? 1 : 0
  source = "./terraform-modules/external-dns"

  cluster_name           = data.terraform_remote_state.stack["app-eks"].outputs.cluster_name
  helm_file              = local.inputs.helm.external_dns
  account_id             = data.aws_caller_identity.current.account_id
  cluster_oidc_client_id = data.terraform_remote_state.stack["app-eks"].outputs.cluster_oidc_provider
  region                 = local.configuration.aws_region
  external_dns_version   = local.configuration.apps.external_dns.version
  domain_filters         = local.configuration.apps.external_dns.domain_filters
}

module "external_secret" {
  count  = local.configuration.apps.external_secret.enabled ? 1 : 0
  source = "./terraform-modules/external-secret"

  external_secret_version = local.configuration.apps.external_secret.version
}

module "falco" {
  count  = local.configuration.apps.falco.enabled ? 1 : 0
  source = "./terraform-modules/falco"
  
  helm_file     = local.inputs.helm.falco
  falco_version = local.configuration.apps.falco.version
}

module "gitlab_runner" {
  count  = local.configuration.apps.gitlab_runner.enabled ? 1 : 0
  source = "./terraform-modules/gitlab-runner"

  helm_file                    = local.inputs.helm.gitlab_runner
  gitlab_runner_version        = local.configuration.apps.gitlab_runner.version
  cluster_name                 = data.terraform_remote_state.stack["app-eks"].outputs.cluster_name
  bucket_versioning_enabled    = local.configuration.buckets_default_configuration.versioning_enabled
  bucket_logging_enabled       = local.configuration.buckets_default_configuration.logging_enabled
  target_logging_bucket        = data.terraform_remote_state.stack["baseline"].outputs.bucket_logging_name
  s3_kms_key_arn               = local.k8s_s3_kms_key
  runner_cache_expiration_days = local.configuration.apps.gitlab_runner.runner_config.cache_expiration_days
  runner_token                 = local.configuration.apps.gitlab_runner.runner_config.token
  runner_name                  = local.configuration.apps.gitlab_runner.runner_config.name
  runner_tags                  = local.configuration.apps.gitlab_runner.runner_config.tags
  org_name                     = local.configuration.organization_name
  account_id                   = data.aws_caller_identity.current.account_id
  cluster_oidc_client_id       = data.terraform_remote_state.stack["app-eks"].outputs.cluster_oidc_provider
  region                       = local.configuration.aws_region
  tags                         = try(local.configuration.tags, {})
}

module "jaeger" {
  source = "./terraform-modules/jaeger"

  jaeger_helm_file        = local.inputs.helm.jaeger
  jaeger_version          = local.configuration.apps.jaeger.version
  jaeger_enabled          = local.configuration.apps.jaeger.enabled
  jaeger_operator_enabled = local.configuration.apps.jaeger_operator.enabled
}

module "karpenter" {
  count  = local.configuration.apps.karpenter.enabled ? 1 : 0
  source = "./terraform-modules/karpenter"

  helm_file              = local.inputs.helm.karpenter
  karpenter_version      = local.configuration.apps.karpenter.version
  cluster_name           = data.terraform_remote_state.stack["app-eks"].outputs.cluster_name
  cluster_endpoint       = data.terraform_remote_state.stack["app-eks"].outputs.cluster_endpoint 
  manifest_folder        = local.inputs.manifests.karpenter
  provisioners           = local.configuration.apps.karpenter.provisioners 
  account_id             = data.aws_caller_identity.current.account_id
  cluster_oidc_client_id = data.terraform_remote_state.stack["app-eks"].outputs.cluster_oidc_provider
}

module "logging" {
  count  = local.configuration.apps.logging.enabled ? 1 : 0
  source = "./terraform-modules/logging"

  logging_operator_helm_file     = local.inputs.helm.logging
  logging_operator_version       = local.configuration.apps.logging.operator_version
  loki_helm_file                 = local.inputs.helm.loki
  loki_version                   = local.configuration.apps.logging.loki_version
  loki_storage                   = local.configuration.apps.logging.loki_config.storage
  loki_storage_class             = module.efs.storage_class_name
  node_type_monitoring           = local.node_type_monitoring
  output_s3_manifest_file        = local.inputs.manifests.output_s3
  output_loki_manifest_file      = local.inputs.manifests.output_loki
  flow_manifest_file             = local.inputs.manifests.flow
  logging_operator_manifest_file = local.inputs.manifests.logging
  event_tailer_manifest_file     = local.inputs.manifests.event_tailer
  cluster_name                   = data.terraform_remote_state.stack["app-eks"].outputs.cluster_name
  account_id                     = data.aws_caller_identity.current.account_id
  cluster_oidc_client_id         = data.terraform_remote_state.stack["app-eks"].outputs.cluster_oidc_provider
  bucket_versioning_enabled      = local.configuration.buckets_default_configuration.versioning_enabled
  bucket_logging_enabled         = local.configuration.buckets_default_configuration.logging_enabled
  target_logging_bucket          = data.terraform_remote_state.stack["baseline"].outputs.bucket_logging_name
  s3_kms_key_arn                 = local.k8s_s3_kms_key
  org_name                       = local.configuration.organization_name
  region                         = local.configuration.aws_region
  tags                           = try(local.configuration.tags, {})
}

module "kyverno" {
  count  = local.configuration.apps.kyverno.enabled ? 1 : 0
  source = "./terraform-modules/kyverno"
  
  helm_file             = local.inputs.helm.kyverno
}

module "sealed_secrets" {
  count  = local.configuration.apps.sealed_secrets.enabled ? 1 : 0
  source = "./terraform-modules/sealed-secrets"
  
  sealed_secrets_version = local.configuration.apps.sealed_secrets.version
}

module "traefik" {
  count  = local.configuration.apps.traefik.enabled ? 1 : 0
  source = "./terraform-modules/traefik"
  
  helm_file       = local.inputs.helm.traefik
  traefik_version = local.configuration.apps.traefik.version
}

module "metrics_server" {
  source = "./terraform-modules/metrics-server"
  
  metrics_server_version = local.configuration.apps.metrics_server.version
}

module "nginx_controller" {
  count  = local.configuration.apps.nginx_controller.enabled ? 1 : 0
  source = "./terraform-modules/nginx-controller"
  
  nginx_controller_version = local.configuration.apps.nginx_controller.version
  helm_file                = local.inputs.helm.nginx_controller
  certificate_arn          = local.configuration.apps.nginx_controller.use_default_certificate ? data.terraform_remote_state.stack["platform"].outputs.certificates_arn.default : try(local.configuration.nginx_controller.certificate_arn, "")
}

module "node_termination" {
  source = "./terraform-modules/node-termination"
  
  node_termination_version = local.configuration.apps.node_termination.version
}

module "opentelemetry_operator" {
  count  = local.configuration.apps.opentelemetry_operator.enabled ? 1 : 0
  source = "./terraform-modules/opentelemetry-operator"
}

module "signoz" {
  count  = local.configuration.apps.signoz.enabled ? 1 : 0
  source = "./terraform-modules/signoz"

  helm_file              = local.inputs.helm.signoz
  manifest_file          = local.inputs.manifests.signoz
  ingress_type           = local.configuration.apps.signoz.ingress_type
  domain                 = local.default_domain
  elb_controller_enabled = local.configuration.apps.elb_controller.enabled
  subdomain              = try(local.configuration.apps.signoz.subdomain, "signoz") 
  
  depends_on = [ module.elb_controller ]
}


module "prometheus" {
  count  = local.configuration.apps.prometheus.enabled ? 1 : 0
  source = "./terraform-modules/prometheus"

  prometheus_helm_file      = local.inputs.helm.prometheus
  prometheus_version        = local.configuration.apps.prometheus.version
  prometheus_limits         = local.configuration.apps.prometheus.config.limits
  prometheus_requests       = local.configuration.apps.prometheus.config.requests
  prometheus_retention      = local.configuration.apps.prometheus.config.retention
  prometheus_retention_size = local.configuration.apps.prometheus.config.retention_size
  prometheus_storage        = local.configuration.apps.prometheus.config.storage
  cluster_name              = data.terraform_remote_state.stack["app-eks"].outputs.cluster_name
  account_id                = data.aws_caller_identity.current.account_id
  cluster_oidc_client_id    = data.terraform_remote_state.stack["app-eks"].outputs.cluster_oidc_provider
  bucket_versioning_enabled = local.configuration.buckets_default_configuration.versioning_enabled
  bucket_logging_enabled    = local.configuration.buckets_default_configuration.logging_enabled
  target_logging_bucket     = data.terraform_remote_state.stack["baseline"].outputs.bucket_logging_name
  s3_kms_key_arn            = local.k8s_s3_kms_key
  org_name                  = local.configuration.organization_name
  region                    = local.configuration.aws_region
  mimir_enabled             = local.configuration.apps.mimir.enabled
  mimir_helm_file           = local.inputs.helm.mimir
  mimir_version             = local.configuration.apps.mimir.version
  grafana                   = local.configuration.apps.prometheus.config.grafana
  grafana_manifest_file     = local.inputs.manifests.grafana
  node_type_monitoring      = local.node_type_monitoring
  storage_class             = module.efs.storage_class_name
  domain                    = local.default_domain
  elb_controller_enabled    = local.configuration.apps.elb_controller.enabled
  tags                      = try(local.configuration.tags, {})

  depends_on = [ module.elb_controller ]
}

module "rancher" {
  count  = local.configuration.apps.rancher.enabled ? 1 : 0
  source = "./terraform-modules/rancher"

  helm_file              = local.inputs.helm.rancher
  manifest_file          = local.inputs.manifests.rancher
  ingress_type           = local.configuration.apps.rancher.ingress_type
  domain                 = local.default_domain
  rancher_version        = local.configuration.apps.rancher.version
  subdomain              = try(local.configuration.apps.rancher.subdomain, "rancher")
  elb_controller_enabled = local.configuration.apps.elb_controller.enabled

  depends_on = [ module.elb_controller ]
}

module "headlamp" {
  count  = local.configuration.apps.headlamp.enabled ? 1 : 0
  source = "./terraform-modules/headlamp"

  headlamp_helm_file                        = local.inputs.helm.headlamp
  headlamp_clusterrolebinding_manifest_file = local.inputs.manifests.headlamp_headlamp_clusterrolebinding
  headlamp_ingress_manifest_file            = local.inputs.manifests.headlamp_ingress
  headlamp_version                          = local.configuration.apps.headlamp.version
  node_type_app                             = local.node_type_app
  ingress_type                              = local.configuration.apps.headlamp.ingress_type
  domain                                    = local.default_domain
  subdomain                                 = try(local.configuration.apps.headlamp.subdomain, "headlamp")
  cognito_id                                = data.terraform_remote_state.stack["platform"].outputs.cognito_user_pool_id[local.configuration.apps.headlamp.cognito_user_pool_name]
  oidc_client_id                            = data.terraform_remote_state.stack["platform"].outputs.cognito_user_pool_client_ids[local.configuration.apps.headlamp.cognito_user_pool_name][0]
  oidc_client_secret                        = data.terraform_remote_state.stack["platform"].outputs.cognito_user_pool_client_secrets[local.configuration.apps.headlamp.cognito_user_pool_name][0]
  cluster_name                              = data.terraform_remote_state.stack["app-eks"].outputs.cluster_name
  region                                    = local.configuration.aws_region
  elb_controller_enabled                    = local.configuration.apps.elb_controller.enabled

  depends_on = [ module.elb_controller ]
}

module "opencost" {
  count  = local.configuration.apps.opencost.enabled ? 1 : 0
  source = "./terraform-modules/opencost"

  helm_file                 = local.inputs.helm.opencost
  opencost_version          = local.configuration.apps.opencost.version
  cluster_name              = data.terraform_remote_state.stack["app-eks"].outputs.cluster_name
  account_id                = data.aws_caller_identity.current.account_id
  cluster_oidc_client_id    = data.terraform_remote_state.stack["app-eks"].outputs.cluster_oidc_provider
  bucket_versioning_enabled = local.configuration.buckets_default_configuration.versioning_enabled
  bucket_logging_enabled    = local.configuration.buckets_default_configuration.logging_enabled
  target_logging_bucket     = data.terraform_remote_state.stack["baseline"].outputs.bucket_logging_name
  s3_kms_key_arn            = local.k8s_s3_kms_key
  org_name                  = local.configuration.organization_name
  region                    = local.configuration.aws_region
  tags                      = try(local.configuration.tags, {})
}