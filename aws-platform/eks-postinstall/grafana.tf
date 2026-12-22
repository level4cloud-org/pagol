# resource "helm_release" "grafana" {
#   count            = local.workspace.grafana.enabled ? 1 : 0
#   name             = "grafana"
#   chart            = "grafana"
#   repository       = "https://grafana.github.io/helm-charts"
#   namespace        = "monitoring"
#   create_namespace = true
#   version          = try(local.workspace.grafana.version,"6.24.1")

#   set {
#     name  = "rbac.serviceAccount.create"
#     value = true
#   }

#   set {
#     name  = "rbac.serviceAccount.name"
#     value = "grafana"
#   }

#   set {
#     name  = "rbac.serviceAccount.annotations.eks\\.amazonaws\\.com/role-arn"
#     value = aws_iam_role.cloudwatch_iam_role.arn
#   }


#   set {
#     name  = "persistence.enabled"
#     value = true
#   }

#   set {
#     name  = "persistence.storageClassName"
#     value = "efs-sc"
#   }


#   set {
#     name  = "ingress.enabled"
#     value = false
#   }


#   set {
#     name  = "ingress.hosts[0]"
#     value = local.workspace.grafana.hostname
#   }  

# }


#   resource "kubectl_manifest" "grafana" {
#   count      = local.workspace.grafana.enabled ? 1 : 0
#   depends_on = [helm_release.rancher,module.load_balancer_controller]
#   yaml_body  = templatefile("${path.module}/manifests/grafana.yaml", 
#    {
#        hostname = local.workspace.grafana.hostname})
# }