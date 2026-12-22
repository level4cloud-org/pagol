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
| [aws_iam_role.ec2_scheduler_automation_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.ec2_scheduler_event_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |

## Inputs

No inputs.

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_event_role"></a> [event\_role](#output\_event\_role) | ARN of the IAM role assumed by AWS events to start SSM Automation in order to execute shutdown schedule. |
| <a name="output_ssm_role"></a> [ssm\_role](#output\_ssm\_role) | ARN of the IAM role assumed by SSM Automation which allows to execute shutdown schedule. |
<!-- END_TF_DOCS -->