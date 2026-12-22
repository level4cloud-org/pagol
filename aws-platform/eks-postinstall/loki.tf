resource "aws_s3_bucket" "loki" {
  bucket_prefix = "st-loki"    
  acl = "private"
  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        sse_algorithm = "AES256"
      }
    }
  }
}

resource "helm_release" "loki" {
  depends_on = [aws_s3_bucket.loki,aws_iam_role.loki_s3_iam_role]
  count            = local.workspace.loki.enabled ? 1 : 0
  name             = "loki"
  chart            = "loki"
  repository       = "https://grafana.github.io/helm-charts"
  namespace        = "monitoring"
  wait             = false
  create_namespace = true
  version          = try(local.workspace.loki.version,"3.3.1")
   

  set {
    name  = "serviceAccount.name"
    value = "loki"
  }     

  set {
    name  = "serviceAccount.annotations.eks\\.amazonaws\\.com/role-arn"
    value = aws_iam_role.loki_s3_iam_role.arn
  }

 set {
    name  = "loki.auth_enabled"
    value = false
  }     

 set {
    name  = "loki.commonConfig.replication_factor"
    value = local.workspace.loki.replication_factor
  }     

 set {
    name  = "loki.limits_config.reject_old_samples"
    value = true
  }

 set {
    name  = "loki.limits_config.reject_old_samples_max_age"
    value = "24h"
  }  

 set {
    name  = "loki.storage.bucketNames.chunks"
    value = aws_s3_bucket.loki.bucket
  }    

 set {
    name  = "loki.storage.bucketNames.ruler"
    value = aws_s3_bucket.loki.bucket
  } 

 set {
    name  = "loki.storage.bucketNames.admin"
    value = aws_s3_bucket.loki.bucket
  }     

 set {
    name  = "loki.storage.type"
    value = local.workspace.loki.storage_type
  } 

 set {
    name  = "loki.storage.s3.region"
    value = local.workspace.aws_region
  } 

  set {
    name  = "singleBinary.replicas"
    value = "3"
  }

  set {
    name  = "singleBinary.persistence.storageClass"
    value = "efs-sc"
  }
  
  set {
  name  = "installCRDs"
  value = "true"
  }

  set {
    name  = "singleBinary.enabled"
    value = "true"
  }

    set { 
    name  = "singleBinary.resources.limits.cpu"
    value = local.workspace.loki.limits.cpu
  }  

  set {
    name  = "singleBinary.resources.limits.memory"
    value = local.workspace.loki.limits.memory
  }    

  set {
    name  = "singleBinary.resources.requests.cpu"
    value = local.workspace.loki.requests.cpu
  }  

  set {
    name  = "singleBinary.resources.requests.memory"
    value = local.workspace.loki.requests.memory
  } 
  



}

resource "kubectl_manifest" "loki" {
  count      = local.workspace.loki.enabled ? 1 : 0
  depends_on = [helm_release.loki, module.load_balancer_controller]
  yaml_body = templatefile("${path.module}/manifests/loki-ingress.yaml",
    {
      hostname   = local.workspace.loki.hostname,
      group_name = "${local.workspace.loki.load_balance_type == "internal" ? "internal" : "internet-facing"}",
      schema     = "${local.workspace.loki.load_balance_type == "internal" ? "internal" : "internet-facing"}"
  })
}