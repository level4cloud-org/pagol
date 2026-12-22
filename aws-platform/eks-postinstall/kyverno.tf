resource "helm_release" "kyverno" {
    count = local.workspace.kyverno.enabled ? 1 : 0
    name = "kyverno"
    chart = "kyverno"
    repository = "https://kyverno.github.io/kyverno/"
    namespace = "kyverno"
    create_namespace = true
    version = local.workspace.kyverno.version
}