<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_kubectl"></a> [kubectl](#requirement\_kubectl) | >= 1.14.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_helm"></a> [helm](#provider\_helm) | n/a |
| <a name="provider_kubectl"></a> [kubectl](#provider\_kubectl) | >= 1.14.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [helm_release.argo_rollouts](https://registry.terraform.io/providers/hashicorp/helm/latest/docs/resources/release) | resource |
| [helm_release.argocd](https://registry.terraform.io/providers/hashicorp/helm/latest/docs/resources/release) | resource |
| [kubectl_manifest.argocd](https://registry.terraform.io/providers/gavinbunney/kubectl/latest/docs/resources/manifest) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_argo_rollouts_helm_file"></a> [argo\_rollouts\_helm\_file](#input\_argo\_rollouts\_helm\_file) | Path to the Helm values file for Argo Rollouts deployment. | `string` | n/a | yes |
| <a name="input_argo_rollouts_version"></a> [argo\_rollouts\_version](#input\_argo\_rollouts\_version) | Version of the Argo Rollouts chart to be deployed. | `string` | n/a | yes |
| <a name="input_argocd_helm_file"></a> [argocd\_helm\_file](#input\_argocd\_helm\_file) | Path to the Helm values file for ArgoCD deployment. | `string` | n/a | yes |
| <a name="input_argocd_manifest_file"></a> [argocd\_manifest\_file](#input\_argocd\_manifest\_file) | Path to the Kubernetes manifest file for ArgoCD (used by kubectl\_manifest). | `string` | n/a | yes |
| <a name="input_argocd_version"></a> [argocd\_version](#input\_argocd\_version) | Version of the ArgoCD chart to be deployed. | `string` | n/a | yes |
| <a name="input_domain"></a> [domain](#input\_domain) | Root domain for the ingress. | `string` | n/a | yes |
| <a name="input_elb_controller_enabled"></a> [elb\_controller\_enabled](#input\_elb\_controller\_enabled) | Flag indicating whether the ELB load balancer controller is enabled. | `bool` | `false` | no |
| <a name="input_ingress_type"></a> [ingress\_type](#input\_ingress\_type) | Ingress type of the service. Valid values are internet-facing and internal. | `string` | `"internal"` | no |
| <a name="input_node_type_app"></a> [node\_type\_app](#input\_node\_type\_app) | Architecture type of cluster node. Valid values are generalx86 and general. | `string` | n/a | yes |

## Outputs

No outputs.
<!-- END_TF_DOCS -->