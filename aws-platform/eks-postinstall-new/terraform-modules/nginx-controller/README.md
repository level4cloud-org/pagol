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
| [helm_release.nginx_controller](https://registry.terraform.io/providers/hashicorp/helm/latest/docs/resources/release) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_certificate_arn"></a> [certificate\_arn](#input\_certificate\_arn) | ARN of the ACM certificate for Nginx Ingress Controller. | `string` | n/a | yes |
| <a name="input_helm_file"></a> [helm\_file](#input\_helm\_file) | Path to the Helm values file for Nginx Ingress Controller. | `string` | n/a | yes |
| <a name="input_nginx_controller_version"></a> [nginx\_controller\_version](#input\_nginx\_controller\_version) | Version of the Nginx Ingress Controller Helm chart to be deployed. | `string` | n/a | yes |

## Outputs

No outputs.
<!-- END_TF_DOCS -->