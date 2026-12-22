resource "aws_s3_bucket" "mimir" {
  bucket = "mimir-prometheus-pagol"    
  acl = "private"
  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        sse_algorithm = "AES256"
      }
    }
  }
}

resource "helm_release" "mimir" {
  depends_on       = [aws_s3_bucket.mimir,aws_iam_role.mimir_s3_iam_role]
  count            = local.workspace.mimir.enabled ? 1 : 0
  name             = "mimir-distributed"
  chart            = "mimir-distributed"
  repository       = "https://grafana.github.io/helm-charts"
  namespace        = "monitoring"
  create_namespace = true
  wait = false
  timeout = 2400
  version          = try(local.workspace.mimir.version, "5.1.0")

  set {
    name  = "mimir.structuredConfig.limits.max_global_series_per_metric"
    value = 100000
  }

  set {
    name  = "mimir.structuredConfig.limits.ingestion_rate"
    value = 100000
  }

  set {
    name  = "mimir.structuredConfig.limits.ingestion_burst_size"
    value = 500000
  }

  set {
    name  = "mimir.structuredConfig.blocks_storage.backend"
    value = "s3"
  }

  set {
    name  = "mimir.structuredConfig.blocks_storage.s3.endpoint"
    value = "s3.${local.workspace.aws_region}.amazonaws.com"
  }

  set {
    name  = "mimir.structuredConfig.blocks_storage.s3.region"
    value = local.workspace.aws_region
  }

  set {
    name  = "mimir.structuredConfig.blocks_storage.s3.bucket_name"
    value = aws_s3_bucket.mimir.bucket
  }

## SERVICE ACCOUNT

  set {
    name  = "serviceAccount.name"
    value = "grafana-mimir"
  }

  set {
    name  = "serviceAccount.annotations.eks\\.amazonaws\\.com/role-arn"
    value = aws_iam_role.mimir_s3_iam_role.arn
  }

  ## ALERT MANAGER

  set {
    name  = "alertmanager.enabled"
    value = false
  }

  ## OVERRIDES_EXPORTER 
  set {
    name  = "overrides_exporter.enabled"
    value = false
  }

  ## RULER
  set {
    name  = "ruler.enabled"
    value = false
  }

  ## NGINX
  set {
    name  = "nginx.resources.requests.cpu"
    value = "100m"
  }

  set {
    name  = "nginx.resources.requests.memory"
    value = "128Mi"
  }

  set {
    name  = "nginx.resources.limits.cpu"
    value = "100m"
  }

  set {
    name  = "nginx.resources.limits.memory"
    value = "128Mi"
  }


  ## COMPACTOR
  set {
    name  = "compactor.persistentVolume.enabled"
    value = true
  }

  set {
    name  = "compactor.persistentVolume.size"
    value = "20Gi"
  }
  
  set {
    name  = "compactor.persistentVolume.storageClass"
    value = "efs-sc"
  }

  set {
    name  = "compactor.resources.requests.cpu"
    value = "200m"
  }

  set {
    name  = "compactor.resources.requests.memory"
    value = "256Mi"
  }

  set {
    name  = "compactor.resources.limits.cpu"
    value = "200m"
  }

  set {
    name  = "compactor.resources.limits.memory"
    value = "256Mi"
  }

  ## DISTRIBUTOR
  set {
    name  = "distributor.replicas"
    value = 1
  }

  set {
    name  = "distributor.resources.requests.cpu"
    value = "1000m"
  }

  set {
    name  = "distributor.resources.requests.memory"
    value = "512Mi"
  }

  set {
    name  = "distributor.resources.limits.cpu"
    value = "1000m"
  }

  set {
    name  = "distributor.resources.limits.memory"
    value = "512Mi"
  }

  # INGESTER
  set {
    name  = "ingester.persistentVolume.enabled"
    value = true
  }

  set {
    name  = "ingester.persistentVolume.size"
    value = "20Gi"
  }
  
  set {
    name  = "ingester.persistentVolume.storageClass"
    value = "efs-sc"
  }

  set {
    name  = "ingester.replicas"
    value = 1
  }

  set {
    name  = "ingester.resources.requests.cpu"
    value = "500m"
  }

  set {
    name  = "ingester.resources.requests.memory"
    value = "1024Mi"
  }

  set {
    name  = "ingester.resources.limits.cpu"
    value = "500m"
  }

  set {
    name  = "ingester.resources.limits.memory"
    value = "1024Mi"
  }

  ## overrides_exporter
  set {
    name  = "overrides_exporter.replicas"
    value = 1
  }

  set {
    name  = "overrides_exporter.resources.requests.cpu"
    value = "200m"
  }

  set {
    name  = "overrides_exporter.resources.requests.memory"
    value = "256Mi"
  }

  set {
    name  = "overrides_exporter.resources.limits.cpu"
    value = "200m"
  }

  set {
    name  = "overrides_exporter.resources.limits.memory"
    value = "256Mi"
  }

  ## QUERIER

  set {
    name  = "querier.replicas"
    value = 1
  }

  set {
    name  = "querier.resources.requests.cpu"
    value = "200m"
  }

  set {
    name  = "querier.resources.requests.memory"
    value = "256Mi"
  }

  set {
    name  = "querier.resources.limits.cpu"
    value = "200m"
  }

  set {
    name  = "querier.resources.limits.memory"
    value = "256Mi"
  }

  ## QUERY_FRONTEND

  set {
    name  = "query_frontend.replicas"
    value = 1
  }

  set {
    name  = "query_frontend.resources.requests.cpu"
    value = "200m"
  }

  set {
    name  = "query_frontend.resources.requests.memory"
    value = "256Mi"
  }

  set {
    name  = "query_frontend.resources.limits.cpu"
    value = "200m"
  }

  set {
    name  = "query_frontend.resources.limits.memory"
    value = "256Mi"
  }

  ### STORE GATEWAY
  set {
    name  = "store_gateway.persistentVolume.enabled"
    value = true
  }

  set {
    name  = "store_gateway.persistentVolume.size"
    value = "20Gi"
  }
  
  set {
    name  = "store_gateway.persistentVolume.storageClass"
    value = "efs-sc"
  }

  set {
    name  = "store_gateway.replicas"
    value = 1
  }

  set {
    name  = "store_gateway.resources.requests.cpu"
    value = "200m"
  }

  set {
    name  = "store_gateway.resources.requests.memory"
    value = "256Mi"
  }

  set {
    name  = "store_gateway.resources.limits.cpu"
    value = "200m"
  }

  set {
    name  = "store_gateway.resources.limits.memory"
    value = "256Mi"
  }

  ## Query_scheduler
  set {
    name  = "query_scheduler.enabled"
    value = false
  }

  # Memcached-chunks

  set {
    name  = "memcached-chunks.enabled"
    value = false
  }

  # memcached-index-queries
  set {
    name  = "memcached-index-queries.enabled"
    value = false
  }

  # memcached-metadata
  set {
    name  = "memcached-metadata.enabled"
    value = false
  }

  # memcached-results
  set {
    name  = "memcached-results.enabled"
    value = false
  }

  # minio
  set {
    name  = "minio.enabled"
    value = false
  }

}