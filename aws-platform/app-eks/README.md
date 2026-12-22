# app-EKS Terraform Stack
This stack manages the creation of EKS cluster and Node Groups.

![Diagram](./images/eks.png)

## Index
- [app-EKS Terraform Stack](#app-eks-terraform-stack)
  - [Index](#index)
  - [Folders and Files](#folders-and-files)
    - [/.stack-outputs](#stack-outputs)
    - [/assets](#assets)
    - [/images](#images)
    - [/inputs](#inputs)
    - [/terraform-modules](#terraform-modules)
    - [\_backend.tf](#_backendtf)
    - [\_data.tf](#_datatf)
    - [\_locals.tf](#_localstf)
    - [\_providers.tf](#_providerstf)
    - [\_settings.tf](#_settingstf)
    - [config.workspace.yaml](#configworkspaceyaml)
    - [inputs.tf](#inputstf)
    - [main.tf](#maintf)
    - [outputs.tf](#outputstf)
  - [Configuration Variables](#configuration-variables)
  - [Workspaces](#workspaces)
  - [Modules](#modules)
    - [eks-cluster](#eks-cluster)
    - [eks-kms-ebs](#eks-kms-ebs)
    - [eks-launch-template](#eks-launch-template)
    - [eks-node-iam-role](#eks-node-iam-role)
    - [kms-ebs](#kms-ebs)
  - [Stack Inputs (config.workspace.yaml)](#stack-inputs-configworkspaceyaml)
  - [API Gateway Inputs (/inputs/workspace/api-gateway.yaml)](#api-gateway-inputs-inputsworkspaceapi-gatewayyaml)
  - [AutoScaling Group Inputs (/inputs/workspace/autoscaling.yaml)](#autoscaling-group-inputs-inputsworkspaceautoscalingyaml)
  - [EC2 Instance Inputs (/inputs/workspace/ec2.yaml)](#ec2-instance-inputs-inputsworkspaceec2yaml)
  - [ECR Inputs (/inputs/workspace/ec2.yaml)](#ecr-inputs-inputsworkspaceec2yaml)
  - [Lambda Inputs (/inputs/workspace/lambda.yaml)](#lambda-inputs-inputsworkspacelambdayaml)
  - [Load Balancer Inputs (/inputs/workspace/load-balancer.yaml)](#load-balancer-inputs-inputsworkspaceload-balanceryaml)
  - [Stack Outputs](#stack-outputs-1)
  - [Author](#author)

## Folders and Files

### /.stack-outputs
This folder is designated for storing output files from root stack and others stacks. The root.json file holds the output from the **aws-root** stack. As this stack isn't stored in the S3 backend, all subsequent stacks must include this file to retrieve information from **aws-root**.

### /assets
This folder is designated for storing non-source code files and resources that are used by the application, such as OpenAPI and Lambda files.

### /images
This folder contains images for the README.

### /inputs
This folder is organized by workspaces. Each workspace contains specific YAML configuration files for each resource to be created, such as API Gateway and Lambdas. These YAML files are loaded in the **inputs.tf** file, and their variables are utilized by Terraform in the creation of resources.

### /terraform-modules
This folder is designated for storing Terraform modules.

### _backend.tf
Defines the configuration for Terraform's backend, specifying where and how Terraform stores its state. Additionally, it defines a local variable to retrieve outputs from the **aws-root** stack. Currently, the backend is stored in an S3 bucket on the shared-services account.

### _data.tf
Defines data sources to fetch external data, specifically from previous stacks such as **network**.

### _locals.tf
Defines some local variables and expressions that are used in the **main.tf** file. Specifically for this stack, the **locals.tf** file contains the configuration of the EKS cluster's node groups per workspace.

### _providers.tf
Specifies provider configurations, defining the cloud providers or services that Terraform will use to manage the infrastructure.

### _settings.tf
Includes additional configuration settings, such as the setup for the AWS provider to assume *InfraDeployAccess* role for executing the stack and the definition of a local variable named *configuration*. 

### config.workspace.yaml
This file contains variables that Terraform will load and utilize to configure modules and resources. Each workspace should have its own file.

### inputs.tf
Organizes paths to the input files through local variables. This streamlined structure simplifies the management and accessibility of input variables across the project.

### main.tf
The main Terraform file orchestrates the deployment of infrastructure by making module calls. This modular approach enhances maintainability, scalability, and readability, allowing for the independent management and configuration of different aspects of the infrastructure.

### outputs.tf
This file defines the output variables that are exposed to the user after a Terraform apply. 

## Configuration Variables
All configuration settings are loaded from the file `config.${terraform.workspace}.yaml` using the variable *configuration*, which is defined in the file **_settings.tf**. 

This allows variables in the YAML file to be accessed through `local.configuration.my_variable`, and their values may vary depending on the selected workspace.

It is worth noting that some modules may have specific configuration files located in the **/inputs** folder.

## Workspaces
- nonprod - which file is `config.nonprod.yaml`
- prod - which file is `config.prod.yaml`

## Modules

### eks-cluster

The `eks-cluster` module orchestrates the deployment and management of an Amazon EKS cluster and its nodes.

### eks-kms-ebs

The `eks-kms-ebs` focuses on setting up the KMS key required for encrypting EBS volumes within Amazon EKS nodes.

### eks-launch-template

The `eks-launch-template` module handles the creation of launch templates for Amazon EKS nodes.

### eks-node-iam-role

The `eks-node-iam-role` module creates the IAM role needed for EKS worker nodes.

### kms-ebs

The `kms-ebs`  module is responsible for creating a Key Management Service (KMS) key specifically used for encrypting EBS volumes.

## Stack Inputs (config.workspace.yaml)

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| aws_region | The AWS region where resources will be deployed. | `string` | n/a | yes |
| ecreate_cluster | Whether to create EKS cluster and associated resources. | `bool` | `true` | yes |
| name | Name of the EKS cluster. | `string` | n/a | yes |
| version | Kubernetes `<major>.<minor>` version to use for the EKS cluster. | `string` | n/a | yes |
| number_of_subnets | Number of subnets to deploy the cluster. | `number` | n/a | yes |
| aws_auth.roles | List of role maps to add to the aws-auth configmap. By default, InfraDeployAccess, orgDNXAccess and AdministratorAccess roles are added. | `list(any)` | `[]` | no |
| aws_auth.users | List of user maps to add to the aws-auth configmap. | `list(any)` | `[]` | no |
| aws_auth.accounts | List of account maps to add to the aws-auth configmap. | `list(any)` | `[]` | no |
| cluster_security_group_additional_rules | List of additional security group rules to add to the node security group created. Set `source_cluster_security_group = true` inside rules to set the `cluster_security_group` as source. | `any` | `[]` | no |
| endpoint_public_access_cidrs | List of CIDR blocks which can access the Amazon EKS public API server endpoint. | `list(string)` | `["0.0.0.0/0"]` | yes |
| karpenter.enabled | Whether to create Karpenter launch template for EKS Cluster. | `bool` | `false` | no |
| karpenter.ami_node.ami | AMI ID for filtering an image for Karpenter launch template. | `string` | n/a | no |
| karpenter.ami_node.architecture | Architecture for filtering an image for Karpenter launch template. | `bool` | `false` | no |
| karpenter.volume_size | EBS root volume size in gigabytes for Karpenter launch template. | `number` | `40` | no |
| karpenter.volume_type | EBS root volume type for Karpenter launch template. | `string` | `gp3` | no |
| karpenter.delete_on_termination | Whether to delete EBS volume on instance termination. | `bool` | `true` | no |
| fargate.enabled | Whether to create Fargate profile for EKS Cluster. | `bool` | `false` | yes |
| fargate.profiles | Map of Fargate Profile definitions to create. | `any` | `{}` | no |
| log_types | A list of the desired control plane logs to enable. For more information, see Amazon EKS Control Plane Logging documentation (https://docs.aws.amazon.com/eks/latest/userguide/control-plane-logs.html). | `list(string)` | `["audit", "api", "authenticator"]` | no |
| tags | A map of tags to add to all resources. | `map(string)` | `{}` | no |
| node_groups | A map of EKS managed node group definitions to create. | `any` | `{}` | yes |
| node_groups.name | Name of the Node Group. | `string` | n/a | yes |
| node_groups.desired_size | The desired number of EC2 instances that the Auto Scaling Group should maintain. | `number` | `1` | yes |
| node_groups.min_size | The minimum number of EC2 instances in the Auto Scaling Group. | `number` | `1` | yes |
| node_groups.max_size |  The maximum number of EC2 instances in the Auto Scaling Group. | `number` | `3` | yes |
| node_groups.capacity_type | Type of capacity associated with the EKS Node Group. Valid values: `ON_DEMAND`, `SPOT`. | `string` | `SPOT` | yes |
| node_groups.volume_size | EBS node volume size in gigabytes. | `number` | `30` | yes |
| node_groups.volume_type | EBS node volume type. | `string` | `gp3` | yes |
| node_groups.delete_on_termination | Whether to delete EBS node volume on termination. | `bool` | `true` | yes |
| node_groups.instance_types | List of instance types associated with the EKS Node Group. | `list(string)` | `[]` | yes |
| node_groups.labels | Key-value map of Kubernetes labels. | `map(string)` | `{}` | yes |
| node_groups.taints | The Kubernetes taints to be applied to the nodes in the node group. Maximum of 50 taints per node group. | `any` | `{}` | yes |
| node_groups.tags | A map of tags to add to all node group resources. | `any` | `{}` | yes |

## API Gateway Inputs (/inputs/workspace/api-gateway.yaml)

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name of the API Gateway. | `string` | n/a | yes |
| type | Type of the API. Valid values are `http` or `rest`. | `string` | `rest` | yes |
| description | Description for the API. | `string` | n/a | no |
| filename | Specifies the file path for the OpenAPI definition file. | `string` | n/a | yes |
| disable_execute_api_endpoint | Whether to disable the default execution API endpoint. | `bool` | `true` | yes |
| create_dns_record |  Whether to create a DNS record (set at `domains`) for the API. | `bool` | n/a | yes |
| endpoint_type | Type of API Gateway endpoint. Valid values are `EDGE`, `PRIVATE` or `REGIONAL`. | `string` | `EDGE` | yes |
| domains | List of custom domains to be created and associated with the API Gateway. `name` is the name of the domain and `api_route_mapping` is the route/path of the API to which you want the custom domain to point. If `use_default_certificate` is false, `certificate_arn` must be set. | <pre>list(object({<br>  name = string<br>  api_route_mapping = string<br>  use_default_certificate = bool<br>  certificate_arn = string<br>}))</pre> | `[]` | yes |

## AutoScaling Group Inputs (/inputs/workspace/autoscaling.yaml)

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name of the AutoScaling group. | `string` | n/a | yes |
| ssm_access | Whether to enable SSM access on ASG instances. This automatically adds the AmazonSSMManagedInstanceCore policy to ASG role. | `bool` | `true` | yes |
| vpn_access | Whether to enable VPN access to ASG instances. | `bool` | `true` | yes |
| apps_access | Whether to enable apps (ECS/EKS) access to ASG instances. | `bool` | `true` | yes |
| internet_access | Whether to enable outbound rule with all trafic from ASG instances. | `bool` | `true` | yes |
| create_ssh_key | Whether to create an SSH key for ASG instances. | `bool` | `false` | yes |
| min_size | Minimum number of instances in the Auto Scaling Group. | `number` | `1` | yes |
| max_size | Maximum number of instances in the Auto Scaling Group. | `number` | n/a | yes |
| desired_capacity | Desired number of instances in the Auto Scaling Group. | `number` | n/a | yes |
| termination_policies | A list of policies to decide how the instances in the Auto Scaling Group should be terminated. The allowed values are `OldestInstance`, `NewestInstance`, `OldestLaunchConfiguration`, `ClosestToNextInstanceHour`, `OldestLaunchTemplate`, `AllocationStrategy`, `Default`. | `list(string)` | `[]` | yes |
| enable_monitoring | Whether to enable detailed monitoring for the instances. | `bool` | `true` | yes |
| use_mixed_instances_policy | Determines whether to use a mixed instances policy for the Auto Scaling Group. | `bool` | `no` | no |
| mixed_instances_policy | Configuration block containing settings to define launch targets for Auto Scaling groups. | `any` | n/a | no |
| block_device_mappings | Specify volumes to attach to the instances besides the volumes specified by the AMI. | `list(any)` | `[]` | no |
| launch_template.create | Whether to create a launch template for ASG. | `bool` | `yes` | yes |
| launch_template.image_id | The AMI from which to launch the instance. | `string` | n/a | yes |
| launch_template.version | Launch template version. Can be version number, `$Latest` or `$Default`. | `string` | n/a | yes |
| launch_template.user_data | User data (in plain text) to provide when launching the instances. | `string` | n/a | no |
| ingress_rules | List of ingress rules for ASG instances security group. You can use either `source_security_group_id` or `cidr_blocks`, but not both simultaneously. | <pre>list(object({<br>   name = string<br>   from_port = number<br>   to_port = number<br>   protocol = string<br>   source_security_group_id = string<br>   cidr_blocks = list(string)<br>   description = string<br>}))</pre> | `[]` | yes |
| iam_role.managed_policies | List of managed policies ARNs to add to ASG instances role. | `list(string)` | `[]` | yes |
| iam_role.policies | List of IAM statements to add to ASG instances role. | `list(any)` | `[]` | yes |
| create_scaling_policy | Whether to create a scaling policy for the Auto Scaling Group. | `bool` | `true` | yes |
| scaling_policies | Map of target scaling policy schedule to create. | `any` | n/a | yes |
| create_schedule | Whether to create scaling schedules for the Auto Scaling Group. | `bool` | `false` | yes |
| schedules | Map of autoscaling group schedule to create. | `map(any)` | `{}` | no |

## EC2 Instance Inputs (/inputs/workspace/ec2.yaml)

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name of the EC2 instance. | `string` | n/a | yes |
| ami | ID of AMI to use for the instance | `string` | n/a | yes |
| instance_type | The type of instance to start. | `string` | `t3.micro` | yes |
| internet_access | Whether to enable outbound rule with all trafic from instance. | `bool` | `true` | yes |
| vpn_access | Whether to enable VPN access to instance. | `bool` | `true` | yes |
| apps_access | Whether to enable apps (ECS/EKS) access to instance. | `bool` | `true` | yes |
| ssm_access | Whether to enable SSM access on instance. This automatically adds the AmazonSSMManagedInstanceCore policy to instance role. | `bool` | `true` | yes |
| create_ssh_key | Whether to create an SSH key for the instance. | `bool` | `false` | yes |
| root_block_device | List of root block devices of the instance. | <pre>list(object({<br>  encrypted = bool<br>  volume_type = string<br>  volume_size = number<br>}))</pre> | `[]` | yes |
| iam_role.managed_policies | List of managed policies ARNs to add to instance role. | `list(string)` | `[]` | yes |
| iam_role.policies | List of IAM statements to add to instance role. | `list(any)` | `[]` | yes |
| ingress_rules | List of ingress rules for instance security group. You can use either `source_security_group_id` or `cidr_blocks`, but not both simultaneously. | <pre>list(object({<br>   name = string<br>   from_port = number<br>   to_port = number<br>   protocol = string<br>   source_security_group_id = string<br>   cidr_blocks = list(string)<br>   description = string<br>}))</pre> | `[]` | yes |
| shutdown_schedule.enabled | Whether to enable schedule to shutdown and start up instance outside business hours. | `bool` | `true` | yes |
| shutdown_schedule.cron_start | Cron expression to define when to trigger a start of the instance. | `string` | `0 10 * * *` | yes |
| shutdown_schedule.cron_stop | Cron expression to define when to trigger a stop of the instance. | `string` | `0 23 * * *` | yes |
| user_data | User data (in plain text) to provide when launching the instance. | `string` | n/a | no |

## ECR Inputs (/inputs/workspace/ec2.yaml)

This module only requires a list of repository names to be created.

## Lambda Inputs (/inputs/workspace/lambda.yaml)

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name of the Lambda function. | `string` | n/a | yes |
| description | Description of the Lambda function. | `string` | n/a | no |
| handler | Lambda function entrypoint in your code. | `string` | n/a | yes |
| runtime | Lambda function runtime. | `string` | n/a | yes |
| architectures | Instruction set architecture for your Lambda function. Valid values are `x86_64` and `arm64`. | `list(string)` | `[]` | no |
| memory_size | The amount of memory in MB your Lambda function can use at runtime. Valid value between 128 MB to 10,240 MB (10 GB), in 64 MB increments. | `number` | `128` | no |
| timeout | The amount of time your Lambda function has to run in seconds. | `number` | `3` | no |
| layers | List of Lambda Layer Version ARNs (maximum of 5) to attach to your Lambda function. | `list(string)` | n/a | yes |
| environment_variables | A map that defines environment variables for the Lambda function. | `map(string)` | `{}` | no |
| iam_role.managed_policies | List of managed policies ARNs to add to Lambda role. | `list(string)` | `[]` | yes |
| iam_role.policies | List of IAM statements to add to Lambda role. | `list(any)` | `[]` | yes |
| local_existing_package | The absolute path to an existing zip file to use. | `string` | n/a | yes |
| enable_vpc | Whether to deploy Lambda in VPC. | `bool` | `false` | yes |
| ingress_rules | List of ingress rules for Lambda security group. You can use either `source_security_group_id` or `cidr_blocks`, but not both simultaneously. | <pre>list(object({<br>   name = string<br>   from_port = number<br>   to_port = number<br>   protocol = string<br>   source_security_group_id = string<br>   cidr_blocks = list(string)<br>   description = string<br>}))</pre> | `[]` | yes | `[]` | yes |

## Load Balancer Inputs (/inputs/workspace/load-balancer.yaml)

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | The resource name and Name tag of the load balancer. | `string` | n/a | yes |
| type | The type of load balancer to create. Valid values are `application` or `network`. | `string` | n/a | yes |
| internal | Whether load balancer is internal or externally facing. | `bool` | `false` | yes |
| hostnames | List of hostnames to create on Route53 ponting to ELB. | `list(string)` | `[]` | yes |
| security_group_rules | Security group rules to add to the security group created. | `any` | `{}` | yes |
| http_tcp_listeners | A list of maps describing the HTTP listeners or TCP ports for this ALB. Required key/values: `port`, `protocol`. Optional key/values: `target_group_index` (defaults to `http_tcp_listeners[count.index]`). | `any` | `[]` | yes |
| http_tcp_listener_rules | A list of maps describing the Listener Rules for this ALB. Required key/values: `actions`, `conditions`. Optional key/values: `priority`, `http_tcp_listener_index` (defaults to `http_tcp_listeners[count.index]`). | `any` | `[]` | yes |
| https_listeners | A list of maps describing the HTTPS listeners for this ALB. Required key/values: `port`, `use_default_certificate`, `certificate_arn` (if `use_default_certificate` is `false`). Optional key/values: `ssl_policy` (defaults to `ELBSecurityPolicy-2016-08`), `target_group_index` (defaults to `https_listeners[count.index]`). | `any` | `[]` | yes |
| https_listener_rules | A list of maps describing the Listener Rules for this ALB. Required key/values: `actions`, `conditions`. Optional key/values: `priority`, `https_listener_index` (defaults to `https_listeners[count.index]`). | `list(string)` | `[]` | yes |
| extra_ssl_certs | A list of maps describing any extra SSL certificates to apply to the HTTPS listeners. Required key/values: `certificate_arn`, `https_listener_index` (the index of the listener within https_listeners which the cert applies toward). | `list(map(string))` | `[]` | yes |
| target_groups | A list of maps containing key/value pairs that define the target groups to be created. Order of these maps is important and the index of these are to be referenced in listener definitions. Required key/values: `name`, `backend_protocol`, `backend_port`. | `any` | `[]` | yes |

## Stack Outputs

| Name | Description |
|------|-------------|
| apps_security_group_id | The security group ID associated with the Amazon EKS cluster's nodes. |
| aws_auth_configmap_data | AWS authentication ConfigMap data for the Amazon EKS cluster. |
| cluster_certificate_authority_data | The base64-encoded certificate data from the Amazon EKS cluster's certificate authority. |
| cluster_endpoint | The endpoint for the Amazon EKS cluster. |
| cluster_name | The name of the Amazon EKS cluster. |
| cluster_nodes_role_id | The AWS Identity and Access Management (IAM) role ID associated with the Amazon EKS cluster's nodes. |
| cluster_nodes_security_group_id | The security group ID associated with the Amazon EKS cluster's nodes. |
| cluster_oidc_provider | Information about the OIDC identity provider from the Amazon EKS cluster. |
| node_group_names | List of node group names. |

## Deploying

### 1. Export Workspace

* shared-services: `export WORKSPACE=shared-services-us-east-1-default`

### 2. Google/Azure SSO Authentication
```
make google-auth
# or
make azure-auth
```

### 3. terraform init
```
make init
```

### 4. terraform plan
```
make plan
```

### 5. terraform apply
```
make apply
```

## Author

Stack managed by [DNXBrasil](https://dnxbrasil.com).