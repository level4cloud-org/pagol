<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_kubectl"></a> [kubectl](#requirement\_kubectl) | >= 1.14.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | n/a |
| <a name="provider_helm"></a> [helm](#provider\_helm) | n/a |
| <a name="provider_kubectl"></a> [kubectl](#provider\_kubectl) | >= 1.14.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_iam_policy.logging_operator](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.loki](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_role.logging_operator](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.loki](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy_attachment.logging_operator](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.loki](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_s3_bucket.logging_operator](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket.loki](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket_logging.logging_operator](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_logging) | resource |
| [aws_s3_bucket_logging.loki](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_logging) | resource |
| [aws_s3_bucket_server_side_encryption_configuration.logging_operator](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_server_side_encryption_configuration) | resource |
| [aws_s3_bucket_server_side_encryption_configuration.loki](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_server_side_encryption_configuration) | resource |
| [aws_s3_bucket_versioning.logging_operator](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_versioning) | resource |
| [aws_s3_bucket_versioning.loki](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_versioning) | resource |
| [helm_release.logging_operator](https://registry.terraform.io/providers/hashicorp/helm/latest/docs/resources/release) | resource |
| [helm_release.loki](https://registry.terraform.io/providers/hashicorp/helm/latest/docs/resources/release) | resource |
| [kubectl_manifest.event](https://registry.terraform.io/providers/gavinbunney/kubectl/latest/docs/resources/manifest) | resource |
| [kubectl_manifest.ks_flow](https://registry.terraform.io/providers/gavinbunney/kubectl/latest/docs/resources/manifest) | resource |
| [kubectl_manifest.ks_output_loki](https://registry.terraform.io/providers/gavinbunney/kubectl/latest/docs/resources/manifest) | resource |
| [kubectl_manifest.ks_output_s3](https://registry.terraform.io/providers/gavinbunney/kubectl/latest/docs/resources/manifest) | resource |
| [kubectl_manifest.logging](https://registry.terraform.io/providers/gavinbunney/kubectl/latest/docs/resources/manifest) | resource |
| [aws_iam_policy_document.logging_operator](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.logging_operator_assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.loki](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.loki_assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_account_id"></a> [account\_id](#input\_account\_id) | AWS account ID. | `string` | n/a | yes |
| <a name="input_bucket_logging_enabled"></a> [bucket\_logging\_enabled](#input\_bucket\_logging\_enabled) | Flag indicating whether bucket logging is enabled. | `bool` | n/a | yes |
| <a name="input_bucket_versioning_enabled"></a> [bucket\_versioning\_enabled](#input\_bucket\_versioning\_enabled) | Flag indicating whether bucket versioning is enabled. | `bool` | n/a | yes |
| <a name="input_cluster_name"></a> [cluster\_name](#input\_cluster\_name) | Name of the Kubernetes cluster. | `string` | n/a | yes |
| <a name="input_cluster_oidc_client_id"></a> [cluster\_oidc\_client\_id](#input\_cluster\_oidc\_client\_id) | Client ID of the OIDC provider for the Kubernetes cluster. | `string` | n/a | yes |
| <a name="input_event_tailer_manifest_file"></a> [event\_tailer\_manifest\_file](#input\_event\_tailer\_manifest\_file) | Path to the Kubernetes manifest file for event tailer. | `string` | n/a | yes |
| <a name="input_flow_manifest_file"></a> [flow\_manifest\_file](#input\_flow\_manifest\_file) | Path to the Kubernetes manifest file for flow. | `string` | n/a | yes |
| <a name="input_logging_operator_helm_file"></a> [logging\_operator\_helm\_file](#input\_logging\_operator\_helm\_file) | Path to the Helm values file for logging operator deployment. | `string` | n/a | yes |
| <a name="input_logging_operator_manifest_file"></a> [logging\_operator\_manifest\_file](#input\_logging\_operator\_manifest\_file) | Path to the Kubernetes manifest file for the logging operator. | `string` | n/a | yes |
| <a name="input_logging_operator_version"></a> [logging\_operator\_version](#input\_logging\_operator\_version) | Version of the logging operator Helm chart to be deployed. | `string` | n/a | yes |
| <a name="input_loki_helm_file"></a> [loki\_helm\_file](#input\_loki\_helm\_file) | Path to the Helm values file for Loki deployment. | `string` | n/a | yes |
| <a name="input_loki_storage"></a> [loki\_storage](#input\_loki\_storage) | Loki storage size. | `string` | n/a | yes |
| <a name="input_loki_storage_class"></a> [loki\_storage\_class](#input\_loki\_storage\_class) | Loki storage class name. | `string` | n/a | yes |
| <a name="input_loki_version"></a> [loki\_version](#input\_loki\_version) | Version of the Loki Helm chart to be deployed. | `string` | n/a | yes |
| <a name="input_node_type_monitoring"></a> [node\_type\_monitoring](#input\_node\_type\_monitoring) | Node type for monitoring. | `string` | n/a | yes |
| <a name="input_org_name"></a> [org\_name](#input\_org\_name) | Name of the organization. | `string` | n/a | yes |
| <a name="input_output_loki_manifest_file"></a> [output\_loki\_manifest\_file](#input\_output\_loki\_manifest\_file) | Path to the Kubernetes manifest file for Loki output. | `string` | n/a | yes |
| <a name="input_output_s3_manifest_file"></a> [output\_s3\_manifest\_file](#input\_output\_s3\_manifest\_file) | Path to the Kubernetes manifest file for S3 output. | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | AWS region. | `string` | n/a | yes |
| <a name="input_s3_kms_key_arn"></a> [s3\_kms\_key\_arn](#input\_s3\_kms\_key\_arn) | ARN of the KMS key used for S3 bucket encryption. | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Common tags to be applied to AWS resources. | `map(string)` | n/a | yes |
| <a name="input_target_logging_bucket"></a> [target\_logging\_bucket](#input\_target\_logging\_bucket) | Target bucket for bucket logging. | `string` | n/a | yes |

## Outputs

No outputs.
<!-- END_TF_DOCS -->