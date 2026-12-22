resource "kubectl_manifest" "load_balance_internal" {
  depends_on = [ module.load_balancer_controller]
  yaml_body = templatefile("${path.module}/manifests/internal-alb.yaml",
    {
      hostname = local.workspace.domain
  })

  lifecycle {
    ignore_changes = all
  }
}



resource "kubectl_manifest" "load_balance_external" {
  depends_on = [module.load_balancer_controller]
  yaml_body = templatefile("${path.module}/manifests/external-alb.yaml",
    {
      hostname = local.workspace.domain
  })
} 
