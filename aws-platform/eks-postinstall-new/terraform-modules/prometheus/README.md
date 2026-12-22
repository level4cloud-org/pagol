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
| [aws_iam_policy.grafana](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.mimir](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_role.grafana](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.mimir](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy_attachment.grafana](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.mimir](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_s3_bucket.prometheus](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket_logging.prometheus](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_logging) | resource |
| [aws_s3_bucket_server_side_encryption_configuration.prometheus](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_server_side_encryption_configuration) | resource |
| [aws_s3_bucket_versioning.prometheus](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_versioning) | resource |
| [helm_release.mimir](https://registry.terraform.io/providers/hashicorp/helm/latest/docs/resources/release) | resource |
| [helm_release.prometheus](https://registry.terraform.io/providers/hashicorp/helm/latest/docs/resources/release) | resource |
| [kubectl_manifest.grafana](https://registry.terraform.io/providers/gavinbunney/kubectl/latest/docs/resources/manifest) | resource |
| [aws_iam_policy_document.grafana](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.grafana_assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.mimir](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.mimir_assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_account_id"></a> [account\_id](#input\_account\_id) | AWS account ID. | `string` | n/a | yes |
| <a name="input_bucket_logging_enabled"></a> [bucket\_logging\_enabled](#input\_bucket\_logging\_enabled) | Flag indicating whether bucket logging is enabled. | `bool` | n/a | yes |
| <a name="input_bucket_versioning_enabled"></a> [bucket\_versioning\_enabled](#input\_bucket\_versioning\_enabled) | Flag indicating whether bucket versioning is enabled. | `bool` | n/a | yes |
| <a name="input_cluster_name"></a> [cluster\_name](#input\_cluster\_name) | Name of the cluster. | `string` | n/a | yes |
| <a name="input_cluster_oidc_client_id"></a> [cluster\_oidc\_client\_id](#input\_cluster\_oidc\_client\_id) | OIDC client ID for the cluster. | `string` | n/a | yes |
| <a name="input_domain"></a> [domain](#input\_domain) | Root domain for Grafana deployment. | `string` | n/a | yes |
| <a name="input_elb_controller_enabled"></a> [elb\_controller\_enabled](#input\_elb\_controller\_enabled) | Flag indicating whether ELB controller is enabled. | `bool` | n/a | yes |
| <a name="input_grafana"></a> [grafana](#input\_grafana) | Configuration settings for Grafana. | `any` | n/a | yes |
| <a name="input_grafana_manifest_file"></a> [grafana\_manifest\_file](#input\_grafana\_manifest\_file) | File path for Grafana manifest. | `string` | n/a | yes |
| <a name="input_mimir_enabled"></a> [mimir\_enabled](#input\_mimir\_enabled) | Flag indicating whether Mimir is enabled. | `bool` | n/a | yes |
| <a name="input_mimir_helm_file"></a> [mimir\_helm\_file](#input\_mimir\_helm\_file) | File path for Mimir Helm values. | `string` | n/a | yes |
| <a name="input_mimir_version"></a> [mimir\_version](#input\_mimir\_version) | Version of Mimir. | `string` | n/a | yes |
| <a name="input_node_type_monitoring"></a> [node\_type\_monitoring](#input\_node\_type\_monitoring) | Node type for monitoring. | `string` | n/a | yes |
| <a name="input_org_name"></a> [org\_name](#input\_org\_name) | Organization name. | `string` | n/a | yes |
| <a name="input_prometheus_helm_file"></a> [prometheus\_helm\_file](#input\_prometheus\_helm\_file) | File path for Prometheus Helm values. | `string` | n/a | yes |
| <a name="input_prometheus_limits"></a> [prometheus\_limits](#input\_prometheus\_limits) | Resource limits for Prometheus. | <pre>object({<br>    cpu    = string<br>    memory = string<br>  })</pre> | n/a | yes |
| <a name="input_prometheus_requests"></a> [prometheus\_requests](#input\_prometheus\_requests) | Resource requests for Prometheus. | <pre>object({<br>    cpu    = string<br>    memory = string<br>  })</pre> | n/a | yes |
| <a name="input_prometheus_retention"></a> [prometheus\_retention](#input\_prometheus\_retention) | Retention period for Prometheus. | `string` | n/a | yes |
| <a name="input_prometheus_retention_size"></a> [prometheus\_retention\_size](#input\_prometheus\_retention\_size) | Retention size for Prometheus. | `string` | n/a | yes |
| <a name="input_prometheus_storage"></a> [prometheus\_storage](#input\_prometheus\_storage) | Storage size for Prometheus. | `string` | n/a | yes |
| <a name="input_prometheus_version"></a> [prometheus\_version](#input\_prometheus\_version) | Version of Prometheus. | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | AWS region. | `string` | n/a | yes |
| <a name="input_s3_kms_key_arn"></a> [s3\_kms\_key\_arn](#input\_s3\_kms\_key\_arn) | ARN of the KMS key for S3. | `string` | n/a | yes |
| <a name="input_storage_class"></a> [storage\_class](#input\_storage\_class) | Storage class name for resources. | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags for AWS resources. | `map(string)` | n/a | yes |
| <a name="input_target_logging_bucket"></a> [target\_logging\_bucket](#input\_target\_logging\_bucket) | Target bucket to store logs. | `string` | n/a | yes |

## Outputs

No outputs.
<!-- END_TF_DOCS -->