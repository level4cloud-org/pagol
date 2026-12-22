# EKS-Postinstall Terraform Stack
This stack manages the deployment of applications on the Kubernetes cluster via Helm charts and manifests. It should be applied after **app-eks** Stack.

![Diagram](./images/eks-postinstall.png)

## Index
- [EKS-Postinstall Terraform Stack](#eks-postinstall-terraform-stack)
  - [Index](#index)
  - [Folders and Files](#folders-and-files)
    - [/.stack-outputs](#stack-outputs)
    - [/eks-utilities](#eks-utilities)
    - [/images](#images)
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
    - [auth\_map](#auth_map)
    - [kms](#kms)
    - [argocd](#argocd)
    - [autoscale](#autoscale)
    - [elb\_controller](#elb_controller)
    - [cert\_manager](#cert_manager)
    - [dapr](#dapr)
    - [ebs](#ebs)
    - [efs](#efs)
    - [external\_dns](#external_dns)
    - [external\_secret](#external_secret)
    - [falco](#falco)
    - [gitlab\_runner](#gitlab_runner)
    - [jaeger](#jaeger)
    - [karpenter](#karpenter)
    - [logging](#logging)
    - [kyverno](#kyverno)
    - [sealed\_secrets](#sealed_secrets)
    - [traefik](#traefik)
    - [metrics\_server](#metrics_server)
    - [nginx\_controller](#nginx_controller)
    - [node\_termination](#node_termination)
    - [opentelemetry\_operator](#opentelemetry_operator)
    - [signoz](#signoz)
    - [prometheus](#prometheus)
    - [rancher](#rancher)
    - [opencost](#opencost)
  - [Stack Inputs (config.workspace.yaml)](#stack-inputs-configworkspaceyaml)
  - [Stack Outputs](#stack-outputs-1)
  - [Author](#author)

## Folders and Files

### /.stack-outputs
This folder is designated for storing output files from root stack and others stacks. The root.json file holds the output from the **aws-root** stack. As this stack isn't stored in the S3 backend, all subsequent stacks must include this file to retrieve information from **aws-root**.

### /eks-utilities
This folder is designated for storing Helm and Manifests files used by this stack.

### /images
This folder contains images for the README.

### /terraform-modules
This folder is designated for storing Terraform modules.

### _backend.tf
Defines the configuration for Terraform's backend, specifying where and how Terraform stores its state. Additionally, it defines a local variable to retrieve outputs from the **aws-root** stack. Currently, the backend is stored in an S3 bucket on the shared-services account.

### _data.tf
Defines data sources to fetch external data, specifically from previous stacks such as **network** and **app-eks**.

### _locals.tf
Defines some local variables and expressions that are used in the **main.tf** file.

### _providers.tf
Specifies provider configurations, defining the cloud providers or services that Terraform will use to manage the infrastructure.

### _settings.tf
Includes additional configuration settings, such as the setup for the AWS provider to assume *InfraDeployAccess* role for executing the stack and the definition of a local variable named *configuration*. 

### config.workspace.yaml
This file contains variables that Terraform will load and utilize to configure modules and resources. Each workspace should have its own file.

### inputs.tf
Organizes paths to Helm chart values files and Kubernetes manifest files through local variables. This streamlined structure simplifies the management and accessibility of input variables across the project.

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

### auth_map

The `auth_map` module retrieves the AWS authentication config map data from the remote state of the app-eks stack and creates *kubernetes_config_map_v1_data* resource on Kubernetes cluster.

### kms

The `kms` module sets up a Key Management Service (KMS) key for Kubernetes storage (required) and buckets (optional).

### argocd

The `argocd` module deploys ArgoCD, a declarative, GitOps continuous delivery tool for Kubernetes.

### autoscale

The `autoscale` module deploys Cluster Autoscaler for automatic adjustment of the number of nodes in an EKS cluster.

### elb_controller

The `elb_controller` module deploys the AWS Load Balancer Controller for managing Elastic Load Balancers (ELBs) on EKS.

### cert_manager

The `cert_manager` module installs Cert Manager for managing TLS certificates in Kubernetes.

### dapr

The `dapr` module deploys Distributed Application Runtime (Dapr), an event-driven, portable runtime for building microservices.

### ebs

The `ebs` module creates the resource *kubernetes_storage_class_v1* of type gp2-encrypt for Kubernetes cluster.

### efs

The `efs` module deploys Amazon EFS storage and its associated components.

### external_dns

The `external_dns` module configures ExternalDNS to automate DNS record management in Kubernetes.

### external_secret

The `external_secret` module deploys External Secrets to manage external secrets in Kubernetes.

### falco

The `falco` module installs Falco, a runtime security tool for detecting abnormal behavior in applications.

### gitlab_runner

The `gitlab_runner` module deploys GitLab Runner for GitLab CI/CD integration.

### jaeger

The `jaeger` module installs Jaeger and/or Jaeger Operator for distributed tracing in Kubernetes.

### karpenter

The `karpenter` module deploys Karpenter, a node autoscaler for Kubernetes.

### logging

The `logging` module sets up Loki Grafana and Logging Operator for centralized logging and monitoring.

### kyverno

The `kyverno` module installs Kyverno, a Kubernetes-native policy management engine.

### sealed_secrets

The `sealed_secrets` module deploys Sealed Secrets for Kubernetes secrets encryption.

### traefik

The `traefik` module installs Traefik as an ingress controller for Kubernetes.

### metrics_server

The `metrics_server` module deploys the Kubernetes Metrics Server for cluster resource monitoring.

### nginx_controller

The `nginx_controller` module installs NGINX as an ingress controller for Kubernetes.

### node_termination

The `node_termination` module deploys a controller to handle EC2 Spot Instance Termination Notices.

### opentelemetry_operator

The `opentelemetry_operator` module installs the OpenTelemetry Operator for collecting observability data.

### signoz

The `signoz` module installs Signoz, an open-source observability platform.

### prometheus

The `prometheus` module installs Prometheus and Mimir (optional) for monitoring and alerting in Kubernetes.

### rancher

The `rancher` module deploys Rancher, a complete software stack for teams adopting containers.

### opencost

The `opencost` module installs OpenCost, a cloud cost management tool.

## Stack Inputs (config.workspace.yaml)

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| aws_region | The AWS region where resources will be deployed. | `string` | n/a | yes |
| use_default_domain | Whether to use the default domain, created on Network stack, for the apps. | `bool` | `true` | yes |
| custom_domain | The name of the domain to use for the apps if `use_default_domain` is `false`. | `string` | n/a | no |
| default_node_architecture | Type of nodes architecture. | `string` | `x86` | yes |
| buckets_default_configuration.versioning_enabled | Whether to enable versioning for all the apps' buckets created in this stack. | `bool` | `false` | yes |
| buckets_default_configuration.logging_enabled | Whether to enable logging for all the apps' buckets created in this stack. | `bool` | `true` | yes |
| buckets_default_configuration.use_custom_kms | Whether to use a custom/existing KMS key for all the apps' buckets. If `false`, a new KMS Key will be created and used.  | `bool` | `false` | yes |
| buckets_default_configuration.kms_key_arn | KMS Key ARN to use for all the apps' buckets encryption if `buckets_default_configuration.use_custom_kms` is `true`. | `string` | `x86` | yes |
| enable_helm_apps.argocd | Whether to deploy ArgoCD, ArgoRollout and Argo notifications apps. | `bool` | `true` | yes |
| enable_helm_apps.cert_manager | Whether to deploy CertManager app. | `bool` | `false` | yes |
| enable_helm_apps.dapr | Whether to deploy Dapr app. | `bool` | `false` | yes |
| enable_helm_apps.elb_controller | Whether to deploy AWS Ingress Controller app. | `bool` | `true` | yes |
| enable_helm_apps.external_dns | Whether to deploy External DNS app. | `bool` | `true`  | yes |
| enable_helm_apps.external_secret | Whether to deploy External Secret app.| `bool` | `true` | yes |
| enable_helm_apps.falco | Whether to deploy Falco app. | `bool` | `false` | yes |
| enable_helm_apps.gitlab_runner | Whether to deploy GitLab Runner app. | `bool` | `false` | yes |
| enable_helm_apps.jaeger_operator | Whether to deploy Jaeger Operator app. | `bool` | `false` | yes |
| enable_helm_apps.jaeger | Whether to deploy Jaeger app. | `bool` | `false` | yes |
| enable_helm_apps.karpenter | Whether to deploy Karpenter app. | `bool` | `false` | yes |
| enable_helm_apps.kyverno | Whether to deploy Kyverno app. | `bool` | `false` | yes |
| enable_helm_apps.logging | Whether to deploy Loki and Banzai Logging Operator apps. | `bool` | `true` | yes |
| enable_helm_apps.mimir | Whether to deploy Grafana Mimir app. | `bool` | `false` | yes |
| enable_helm_apps.nginx_controller | Whether to deploy Nginx Controller app. | `bool` | `false` | yes |
| enable_helm_apps.opencost | Whether to deploy Opencost app. | `bool` | `false` | yes |
| enable_helm_apps.opentelemetry_operator | Whether to deploy OpenTelemetry Operator app. | `bool` | `false` | yes |
| enable_helm_apps.prometheus | Whether to deploy Prometheus app. | `bool` | `true` | yes |
| enable_helm_apps.rancher | Whether to deploy Rancher app. | `bool` | `true` | yes |
| enable_helm_apps.sealed_secrets | Whether to deploy Bitnami Sealed Secrets app. | `bool` | `true` | yes |
| enable_helm_apps.signoz | Whether to deploy Signoz app. | `bool` | `false` | yes |
| enable_helm_apps.traefik | Whether to deploy Traefik app.| `bool` | `false` | yes |
| helm_chart_versions.argo_cd | ArgoCD version. | `string` | `4.9.11` | yes |
| helm_chart_versions.argo_rollouts | Argo Rollouts version. | `string` | `2.17` | yes |
| helm_chart_versions.autoscale | Autoscale version. | `string` | `9.29.3` | yes  |
| helm_chart_versions.cert_manager | Cert Manager version. | `string` | `v1.11.0` | yes |
| helm_chart_versions.dapr | Dapr version. | `string` | `1.10.7` | yes  |
| helm_chart_versions.efs | EFS version. | `string` | `2.4.9` | yes  |
| helm_chart_versions.elb_controller | ELB Controller version. | `string` | `1.4.2` | yes |
| helm_chart_versions.external_dns | External DNS version. | `string` | `6.5.7` | yes |
| helm_chart_versions.external_secret | External Secret version. | `string` | `0.5.7` | yes |
| helm_chart_versions.falco | Falco version. | `string` | `1.19.4` | yes |
| helm_chart_versions.gitlab_runner | GitLab Runner version. | `string` | `0.40.1` | yes |
| helm_chart_versions.jaeger | Jaeger version. | `string` | `0.71.0` | yes |
| helm_chart_versions.karpenter | Karpenter version. | `string` | `0.13.1` | yes  |
| helm_chart_versions.logging_operator | Logging Operator version. | `string` | `100.1.2+up3.17.4` | yes |
| helm_chart_versions.logging_loki | Logging Loki version. | `string` | `2.12.0` | yes |
| helm_chart_versions.metrics_server | Metrics Server version. | `string` | `3.8.2` | yes |
| helm_chart_versions.mimir | Mimir version. | `string` | `5.1.0` | yes  |
| helm_chart_versions.nginx_controller | Nginx Controller version. | `string` | `4.6.0` | yes |
| helm_chart_versions.node_termination | Node Termination version. | `string` | `0.18.5` | yes |
| helm_chart_versions.opencost | Opencost version. | `string` | `1.19.3` | yes |
| helm_chart_versions.prometheus | Prometheus version. | `string` | `45.5.0` | yes |
| helm_chart_versions.rancher | Rancher version. | `string` | `2.7.6` | yes |
| helm_chart_versions.sealed_secrets | Sealed Secrets version. | `string` | `2.3.0` | yes |
| helm_chart_versions.traefik | Traefik version. | `string` | `22.1.0` | yes |
| prometheus.retention | Retention period for Prometheus. | `string` | `7d` | yes |
| prometheus.requests.cpu | CPU requests for Prometheus. | `string` | `1200m` | yes |
| prometheus.requests.memory | Memory requests for Prometheus. | `string` | `2000Mi` | yes |
| prometheus.limits.cpu | CPU limits for Prometheus. | `string` | `1200m` | yes |
| prometheus.limits.memory | Memory limits for Prometheus. | `string` | `2000Mi` | yes |
| prometheus.storage | Storage size for Prometheus (volume). | `string` | `50Gi` | yes |
| prometheus.retention_size | Retention size for Prometheus. | `string` | `10GiB` | yes |
| prometheus.grafana.ingress_type | Grafana ingress type. Valid values are `internet-facing` or `internal`. | `string` | `internet-facing` | yes |
| prometheus.grafana.storage | Storage size for Grafana (volume). | `string` | `5Gi` | yes |
| prometheus.grafana.requests.cpu | CPU requests for Grafana. | `string` | `200m`| yes |
| prometheus.grafana.requests.memory | Memory requests for Grafana. | `string` | `256Mi` | yes |
| prometheus.grafana.limits.cpu | CPU limits for Grafana. | `string` | `200m` | yes |
| prometheus.grafana.limits.memory | Memory limits for Grafana. | `string` | `256Mi` | yes |
| prometheus.grafana.grafana_ini.enabled | Whether to enable custom configuration in grafana.ini file. | `bool` | `false` | yes |
| prometheus.grafana.grafana_ini.server.root_url | Grafana server root URL. | `string` | n/a | no |
| prometheus.grafana.grafana_ini.auth_azuread.name | Azure AD name. | `string` | n/a | no |
| prometheus.grafana.grafana_ini.auth_azuread.enabled | Whether to enable Azure AD SSO. | `bool` | `false` | no |
| prometheus.grafana.grafana_ini.auth_azuread.allow_sign_up | Whether to allow sign-up for Grafana Azure AD authentication. | `bool` | `false` | no |
| prometheus.grafana.grafana_ini.auth_azuread.client_id | Azure AD client ID. | `string` | n/a | no |
| prometheus.grafana.grafana_ini.auth_azuread.client_secret |  Azure AD client secret. | `string` | n/a | no |
| prometheus.grafana.grafana_ini.auth_azuread.scopes | Azure AD authentication scopes. Valid values are `openid`, `email`, `profile` | `string` | `openid email profile` | no |
| prometheus.grafana.grafana_ini.auth_azuread.auth_url | Azure AD authentication URL. | `string` | n/a | no |
| prometheus.grafana.grafana_ini.auth_azuread.token_url | Azure AD token URL. | `string` | n/a | no |
| nginx_controller.use_default_certificate | Whether to use the default certificate, created on Network stack. | `bool` | `true` | yes |
| nginx_controller.certificate_arn | ARN of the certificate to use if `nginx_controller.use_default_certificate` is `false` | `string` | n/a | no |
| external_dns_domain_filters | Domain filters for External DNS. | `list(string)` | n/a | yes |
| signoz_ingress_type | Signoz ingress type. Valid values are `internet-facing` or `internal`. | `string` | `internet-facing` | yes |
| rancher_ingress_type | Rancher ingress type. Valid values are `internet-facing` or `internal`. | `string` | `internet-facing` | yes |
| argocd_ingress_type | ArgoCD ingress type. Valid values are `internet-facing` or `internal`. | `string` | `internet-facing` | yes |
| logging_loki.retention | Loki retention in hours (x7h). | `string` | `168h` | yes |
| logging_loki.storage | Storage size for Loki (volume). | `string` | `50Gi` | yes |
| logging_loki.requests.cpu | CPU requests for Loki. | `string` | `500m` | yes |
| logging_loki.requests.memory | Memory requests for Loki. | `string` | `256Mi` | yes |
| logging_loki.limits.cpu | CPU limits for Loki. | `string` | `500m` | yes |
| logging_loki.limits.memory | Memory limits for Loki. | `string` | `256Mi` | yes |
| gitlab_runner.name | Name of the GitLab Runner instance. | `string` | n/a | yes |
| gitlab_runner.token | Token used by GitLab Runner to authenticate with GitLab. | `string` | n/a | yes |
| gitlab_runner.tags | Tags associated with the GitLab Runner instance separated by comma. | `string` | `kube,org_name` | yes |
| gitlab_runner.cache_expiration_days | Number of days before cached runner artifacts are cleared. | `number` | `1` | yes |
| karpenter_provisioners | Karpenter node privisioners name (files with these names must exist at /eks-utilities/manifests/karpenter). | `list(string)` | n/a | yes |

## Stack Outputs
This stack has no outputs.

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