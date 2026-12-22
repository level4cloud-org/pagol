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
| [helm_release.falco](https://registry.terraform.io/providers/hashicorp/helm/latest/docs/resources/release) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_falco_version"></a> [falco\_version](#input\_falco\_version) | Version of the Falco Helm chart to be deployed. | `string` | n/a | yes |
| <a name="input_helm_file"></a> [helm\_file](#input\_helm\_file) | Path to the Helm values file for Falco deployment. | `string` | n/a | yes |

## Outputs

No outputs.
<!-- END_TF_DOCS -->