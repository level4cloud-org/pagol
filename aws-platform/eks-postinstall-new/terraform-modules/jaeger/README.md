<!-- BEGIN_TF_DOCS -->
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_helm"></a> [helm](#provider\_helm) | n/a |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [helm_release.jaeger](https://registry.terraform.io/providers/hashicorp/helm/latest/docs/resources/release) | resource |
| [helm_release.jaeger_operator](https://registry.terraform.io/providers/hashicorp/helm/latest/docs/resources/release) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_jaeger_enabled"></a> [jaeger\_enabled](#input\_jaeger\_enabled) | Flag indicating whether Jaeger is enabled. | `bool` | n/a | yes |
| <a name="input_jaeger_helm_file"></a> [jaeger\_helm\_file](#input\_jaeger\_helm\_file) | Path to the Helm values file for Jaeger deployment. | `string` | n/a | yes |
| <a name="input_jaeger_operator_enabled"></a> [jaeger\_operator\_enabled](#input\_jaeger\_operator\_enabled) | Flag indicating whether Jaeger Operator is enabled. | `bool` | n/a | yes |
| <a name="input_jaeger_version"></a> [jaeger\_version](#input\_jaeger\_version) | Version of the Jaeger Helm chart to be deployed. | `string` | n/a | yes |

## Outputs

No outputs.
<!-- END_TF_DOCS -->