<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.22.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 5.22.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_acm_certificate.cert](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/acm_certificate) | resource |
| [aws_route53_record.validation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_domains"></a> [domains](#input\_domains) | A list of domain names for which ACM certificate will be requested. | `list(string)` | n/a | yes |
| <a name="input_hosted_zone_id"></a> [hosted\_zone\_id](#input\_hosted\_zone\_id) | The ID of the Route 53 hosted zone where DNS records for domain validation will be created. | `string` | n/a | yes |
| <a name="input_validate"></a> [validate](#input\_validate) | A boolean variable indicating whether or not to perform domain validation. | `bool` | `true` | no |
| <a name="input_validation_method"></a> [validation\_method](#input\_validation\_method) | The method used for domain validation, e.g., 'DNS' or 'EMAIL'. | `string` | `"DNS"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_arn"></a> [arn](#output\_arn) | The Amazon Resource Name (ARN) of the ACM certificate. |
| <a name="output_dns_validation_records"></a> [dns\_validation\_records](#output\_dns\_validation\_records) | A list of maps representing the domain validation options for the ACM certificate. Each map contains details such as domain name, resource record name, resource record type, and resource record value. |
| <a name="output_id"></a> [id](#output\_id) | The ID of the ACM certificate |
<!-- END_TF_DOCS -->