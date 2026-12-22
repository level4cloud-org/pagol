<!-- BEGIN_TF_DOCS -->
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | n/a |
| <a name="provider_helm"></a> [helm](#provider\_helm) | n/a |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_iam_policy.opencost](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_role.opencost](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy_attachment.opencost](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_s3_bucket.opencost](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket_logging.opencost](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_logging) | resource |
| [aws_s3_bucket_server_side_encryption_configuration.opencost](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_server_side_encryption_configuration) | resource |
| [aws_s3_bucket_versioning.opencost](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_versioning) | resource |
| [helm_release.opencost](https://registry.terraform.io/providers/hashicorp/helm/latest/docs/resources/release) | resource |
| [aws_iam_policy_document.opencost](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.opencost_assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_account_id"></a> [account\_id](#input\_account\_id) | AWS account ID. | `string` | n/a | yes |
| <a name="input_bucket_logging_enabled"></a> [bucket\_logging\_enabled](#input\_bucket\_logging\_enabled) | Whether to enable logging for the OpenCost S3 bucket. | `bool` | n/a | yes |
| <a name="input_bucket_versioning_enabled"></a> [bucket\_versioning\_enabled](#input\_bucket\_versioning\_enabled) | Whether to enable versioning for the OpenCost S3 bucket. | `bool` | n/a | yes |
| <a name="input_cluster_name"></a> [cluster\_name](#input\_cluster\_name) | Name of the cluster. | `string` | n/a | yes |
| <a name="input_cluster_oidc_client_id"></a> [cluster\_oidc\_client\_id](#input\_cluster\_oidc\_client\_id) | OIDC client ID for the Kubernetes cluster. | `string` | n/a | yes |
| <a name="input_helm_file"></a> [helm\_file](#input\_helm\_file) | Path to the Helm values file for OpenCost. | `string` | n/a | yes |
| <a name="input_opencost_version"></a> [opencost\_version](#input\_opencost\_version) | Version of the OpenCost Helm chart to be deployed. | `string` | n/a | yes |
| <a name="input_org_name"></a> [org\_name](#input\_org\_name) | Name of the organization. | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | AWS region where the resources will be provisioned. | `string` | n/a | yes |
| <a name="input_s3_kms_key_arn"></a> [s3\_kms\_key\_arn](#input\_s3\_kms\_key\_arn) | ARN of the AWS KMS key used for server-side encryption of the OpenCost S3 bucket. | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | A map of tags to assign to the OpenCost S3 bucket. | `map(string)` | n/a | yes |
| <a name="input_target_logging_bucket"></a> [target\_logging\_bucket](#input\_target\_logging\_bucket) | The target bucket where to store logs. | `string` | n/a | yes |

## Outputs

No outputs.
<!-- END_TF_DOCS -->