resource "helm_release" "headlamp" {
  name             = "headlamp"
  namespace        = "headlamp"
  repository       = "https://headlamp-k8s.github.io/headlamp/"
  chart            = "headlamp"
  version          = var.headlamp_version
  wait             = false
  create_namespace = true
  values = [templatefile(var.headlamp_helm_file,
    {
      oidc_client_id     = var.oidc_client_id
      oidc_client_secret = var.oidc_client_secret
      oidc_issuer_url    = "https://cognito-idp.${var.region}.amazonaws.com/${var.cognito_id}"
    }
  )]
}

resource "kubectl_manifest" "headlamp_clusterrolebinding" {
  yaml_body  = templatefile(var.headlamp_clusterrolebinding_manifest_file,
    {
      domain     = var.domain
    }
  )
  
  depends_on = [ helm_release.headlamp ]
}

resource "kubectl_manifest" "headlamp_ingress" {
  count = var.elb_controller_enabled ? 1 : 0
  yaml_body  = templatefile(var.headlamp_ingress_manifest_file,
    {
      group_name = var.ingress_type
      scheme     = var.ingress_type
      domain     = var.domain
      subdomain  = var.subdomain
    }
  )
  
  depends_on = [ helm_release.headlamp ]
}

resource "aws_eks_identity_provider_config" "headlamp" {
  cluster_name = var.cluster_name

  oidc {
    client_id                     = var.oidc_client_id
    identity_provider_config_name = "oidc-headlamp"
    issuer_url                    = "https://cognito-idp.${var.region}.amazonaws.com/${var.cognito_id}"
    username_claim                = "email"
    groups_claim                  = "cognito:groups"
    groups_prefix                 = "gid:"
  }
}