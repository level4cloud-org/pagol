<!-- BEGIN_TF_DOCS -->
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | n/a |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_iam_role_policy.kms_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_kms_alias.k8s_s3](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_alias) | resource |
| [aws_kms_alias.k8s_storage](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_alias) | resource |
| [aws_kms_key.k8s_s3](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_key) | resource |
| [aws_kms_key.k8s_storage](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_key) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_cluster_name"></a> [cluster\_name](#input\_cluster\_name) | Name of the Kubernetes cluster. | `string` | n/a | yes |
| <a name="input_create_kms_for_s3"></a> [create\_kms\_for\_s3](#input\_create\_kms\_for\_s3) | Flag indicating whether to create KMS keys for S3. | `bool` | n/a | yes |
| <a name="input_eks_workers_role"></a> [eks\_workers\_role](#input\_eks\_workers\_role) | IAM role for EKS worker nodes. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_s3_key_arn"></a> [s3\_key\_arn](#output\_s3\_key\_arn) | ARN of the KMS key for Kubernetes apps S3 buckets. An empty string is returned if the key doesn't exist. |
| <a name="output_storage_key_arn"></a> [storage\_key\_arn](#output\_storage\_key\_arn) | ARN of the KMS key for Kubernetes storage. |
<!-- END_TF_DOCS -->