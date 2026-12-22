# VPN-Pritunl Terraform Stack
This stack manages the creation of the Pritunl VPN, providing access to resources within private and secure networks.

![Diagram](./images/vpn.png)

## Index
- [VPN-Pritunl Terraform Stack](#vpn-pritunl-terraform-stack)
  - [Index](#index)
  - [Folders and Files](#folders-and-files)
    - [/.stack-outputs](#stack-outputs)
    - [/images](#images)
    - [/terraform-modules](#terraform-modules)
    - [\_backend.tf](#_backendtf)
    - [\_providers.tf](#_providerstf)
    - [\_settings.tf](#_settingstf)
    - [config.workspace.yaml](#configworkspaceyaml)
    - [main.tf](#maintf)
    - [outputs.tf](#outputstf)
  - [Configuration Variables](#configuration-variables)
  - [Workspaces](#workspaces)
  - [Modules](#modules)
    - [vpn-pritunl](#vpn-pritunl)
  - [Stack Inputs (config.workspace.yaml)](#stack-inputs-configworkspaceyaml)
  - [Stack Outputs](#stack-outputs-1)
  - [Author](#author)

## Folders and Files

### /.stack-outputs
This folder is designated for storing output files from root stack and others stacks. The root.json file holds the output from the **aws-root** stack. As this stack isn't stored in the S3 backend, all subsequent stacks must include this file to retrieve information from **aws-root**.

### /images
This folder contains images for the README.

### /terraform-modules
This folder is designated for storing Terraform modules.

### _backend.tf
Defines the configuration for Terraform's backend, specifying where and how Terraform stores its state. Additionally, it defines a local variable to retrieve outputs from the **aws-root** stack. Currently, the backend is stored in an S3 bucket on the shared-services account.

### _providers.tf
Specifies provider configurations, defining the cloud providers or services that Terraform will use to manage the infrastructure.

### _settings.tf
Includes additional configuration settings, such as the setup for the AWS provider to assume *InfraDeployAccess* role for executing the stack and the definition of a local variable named *configuration*. 

### config.workspace.yaml
This file contains variables that Terraform will load and utilize to configure modules and resources. Each workspace should have its own file.

### main.tf
The main Terraform file orchestrates the deployment of infrastructure by making module calls. This modular approach enhances maintainability, scalability, and readability, allowing for the independent management and configuration of different aspects of the infrastructure.

### outputs.tf
This file defines the output variables that are exposed to the user after a Terraform apply. 

## Configuration Variables
All configuration settings are loaded from the file `config.${terraform.workspace}.yaml` using the variable *configuration*, which is defined in the file **_settings.tf**. 

This allows variables in the YAML file to be accessed through `local.configuration.my_variable`, and their values may vary depending on the selected workspace.

## Workspaces
- nonprod - which file is `config.nonprod.yaml`
- prod - which file is `config.prod.yaml`

## Modules

### vpn-pritunl

The `vpn-pritunl` module is responsible for creating VPN Pritunl resources, such as EC2 instance and Load Balancer.

## Stack Inputs (config.workspace.yaml)

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| aws_region | The AWS region where resources will be deployed. | `string` | n/a | yes |
| vpn.name | Name of the VPN. | `string` | n/a | yes |
| vpn.use_default_domain | Whether to use the default domain, created on Network stack, for the VPN. | `bool` | `true` | yes |
| vpn.custom_domain | The name of the domain to use for VPN if `vpn.use_default_domain` is `false`. | `string` | n/a | no |
| vpn.use_default_certificate | Whether to use the default certificate, created on Network stack, in the VPN ELB. | `bool` | `true` | yes |
| vpn.custom_certificate_arn | ARN of the certificate for use in the VPN ELB if `vpn.use_default_certificate` is `false`. | `string` | n/a | no |
| vpn.instance_config.ingress_rules | List of ingress rules for VPN instance security group. You can use either `source_security_group_id` or `cidr_blocks`, but not both simultaneously. | <pre>list(object({<br>   name = string<br>   from_port = number<br>   to_port = number<br>   protocol = string<br>   source_security_group_id = string<br>   cidr_blocks = list(string)<br>   description = string<br>}))</pre> | `[]` | yes |
| vpn.instance_config.cloud_init_file.enabled | Whether to enable user data script when launching VPN instance. | `bool` | `true` | yes |
| vpn.instance_config.cloud_init_file.name | Name of the file to be read when launching VPN instance. | `string` | n/a | yes |
| vpn.instance_config.instance_type | EC2 instance type for VPN instance. | `string` | n/a | yes |
| vpn.instance_config.volume_size | EBS volume size for VPN instance. | `number` | n/a | yes |
| vpn.instance_config.volume_type | EBS volume type for VPN instance. | `string` | `gp3` | yes |
| vpn.instance_config.create_key_pair | Whether to create an SSH key for VPN instance. | `bool` | `false` | yes |
| vpn.instance_config.managed_policies | List of managed policies ARNs to add to VPN instance role. | `list(string)` | `[]` | no |
| vpn.instance_config.monitoring | Whether to enable detailed monitoring on VPN instance. | `bool` | `true` | yes |
| vpn.instance_config.tags | A map of tags to add to VPN instance. | `map(string)` | `{}` | yes |
| vpn.load_balance_config.name | Name of the VPN load balancer. | `string` | n/a | yes |
| vpn.load_balance_config.type | Type of the load balancer for VPN. Valid values are `application` or `network`. | `string` | `network` | yes |
| vpn.load_balance_config.enable_cross_zone_load_balancing | Whether to enable cross zone load balancing. It reduces the need to maintain equivalent numbers of instances in each enabled Availability Zone, and improves your application's ability to handle the loss of one or more instances. | `bool` | `true` | yes |
| vpn.load_balance_config.internet_access | Whether to enable outbound rule with all trafic from ELB. | `bool` | `true` | no |
| vpn.load_balance_config.env | Environment name. | `string` | n/a | yes |
| vpn.load_balance_config.ingress_rules | List of ingress rules for ELB security group. You can use either `source_security_group_id` or `cidr_blocks`, but not both simultaneously. | <pre>list(object({<br>   name = string<br>   from_port = number<br>   to_port = number<br>   protocol = string<br>   source_security_group_id = string<br>   cidr_blocks = list(string)<br>   description = string<br>}))</pre> | `[]` | yes |
| vpn.load_balance_config.targets | List of target groups to be created on VPN load balancer. | `list(any)` | n/a | yes |


## Stack Outputs

| Name | Description |
|------|-------------|
| security_group_id | Pritunl VPN Security Group ID.

## Author

Stack managed by [DNXBrasil](https://dnxbrasil.com).