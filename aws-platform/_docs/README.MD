[![Terraform Version](https://img.shields.io/badge/Terraform-0.13.0-blueviolet)](https://github.com/hashicorp/terraform/releases/tag/v0.13.0)
[![AWSCLI Version](https://img.shields.io/badge/AWSCLI-1.18.44-yellow)](https://github.com/aws/aws-cli/releases/tag/1.18.44)
[![OneCLI Version](https://img.shields.io/badge/OneCLI-0.7.2-blue)](https://github.com/DNXLabs/one-cli/releases/tag/0.7.2)

# DNX ONE - Well Architected AWS Foundations

This Document presents all details on DNX One Well Architected AWS Structure.

All configurations were applied using Infrastructure as Code by terraform using DNX One modules.

The image below summarises the whole AWS Architecture.

![AWS HLD](images/hld_aws.png)

## Table of Contents

1. [Account Structure](#accountstructure)
2. [Networking](#networking)
3. [DNS](#dns)
4. [VPN](#vpn)
5. [Security](#security)
6. [ECR](#ecr)
7. [Storage](#storage)
8. [Configuration Management](#configuration-management)
9. [Logs, Alerts and Audit](#logs-alerts-and-audit)
10. [Billing](#billing)
11. [FAQ](#faq)

## Account Structure

All configurations were applied using Infrastructure as Code by terraform

| AWS Account         | Number       | Description                                                                                                                      |
| ------------------- | ------------ | -------------------------------------------------------------------------------------------------------------------------------- |
| Master              | 922692570731 | Root Organization account containing: Consolidate Billing, AWS Organization, CloudTrail S3 (Simple Storage Service) Buckets.                             |
| Audit               | 731554995671 | The audit account has read-only access and is responsible for storing logs to be used in a possible internal or external audit.  |
| Shared_Services     | 839318532592 | This account has any shared services to be consumed by the AWS structure: ECR repositories                               |
| pagol-bankeiro-nonprod             | 355430234621  | All application workloads for non-production should run into this account. AWS Networking, ECS Clusters, ALBs and Route53 Hosted Zones are hosted into this account.  |
| pagol-bankeiro-prod                | 449647456576 | All application workloads for production should run into this account. AWS Networking, ECS Clusters, ALBs and Route53 Hosted Zones are hosted into this account.        |
| pagol-matera-nonprod            | 934385601246  | All application workloads for non-production should run into this account. AWS Networking, ECS Clusters, ALBs and Route53 Hosted Zones are hosted into this account.  |
| pagol-matera-prod                | 449017856916 | All application workloads for production should run into this account. AWS Networking, ECS Clusters, ALBs and Route53 Hosted Zones are hosted into this account.        |
| pagol-funcao-nonprod             | 501793939592  | All application workloads for non-production should run into this account. AWS Networking, ECS Clusters, ALBs and Route53 Hosted Zones are hosted into this account.  |
| pagol-funcao-prod                | 058999017419 | All application workloads for production should run into this account. AWS Networking, ECS Clusters, ALBs and Route53 Hosted Zones are hosted into this account.        |

![AWS Accounts HLD](images/pagol-Accounts.png)

## Networking

All configurations were applied using Infrastructure as Code by terraform

NonProd, Production and Shared accounts are allowed to have workloads, therefore, the following VPCs (Virtual Private Cloud) have been created:

| AWS Account        | Cidr         | Description       |
| ------------------ | ------------ | ----------------- |
| shared_services    | 0.0.0.0/16   | Number of Nats: 0 |
| bankeiro-nonprod   | 10.47.0.0/16 | Number of Nats: 1 |
| matera-nonprod     | 10.48.0.0/16 | Number of Nats: 0 |
| funcao-nonprod     | 10.49.0.0/16 | Number of Nats: 0 |
| bankeiro-prod      | 10.100.0/16  | Number of Nats: 0 |
| matera-prod        | 10.101.0.0/16| Number of Nats: 0 |
| funcao-prod        | 10.102.0.0/16| Number of Nats: 0 |

>Note: The Cidr's and the Nats(NAT Gateways) tha are in 0, means that they were not implemented yet

### Subnets

Inside every VPC (Virtual Private Cloud) there are subnets to manage network traffic within the VPC leveraging robust security layers for your environments.

| Subnets Layer | Description                                      |
| ------------- | ------------------------------------------------ |
| Public DMZ    | This layer has public access, typically all workloads here will have a public access endpoint. AWS LoadBalancers and AWS NATs (Network Address Translation) will be deployed into this layer. |
| Private       | Private subnets are not public access, only public and secure subnets can reach this layer. All outbound requests are routed to NATs (Network Address Translation) deployed on the public layer. Application workloads should be deployed into this layer. |
| Secure        | Secure subnets are not public access, they are only accessible from Private subnets and are ideal for data storage services. |

| AWS Account      | Subnet Type | Cidr            | Availabillity Zone |
| ---------------- | ----------- | --------------- | ------------------ |
| bankeiro-nonprod | Public-A    | 10.47.0.0/20    |   us-east-1a       |
| bankeiro-nonprod | Public-B    | 10.47.16.0/20   |   us-east-1b       |
| bankeiro-nonprod | Public-C    | 10.47.32.0/20   |   us-east-1c       |
| bankeiro-nonprod | Private-A   | 10.47.80.0/20   |   us-east-1a       |
| bankeiro-nonprod | Private-B   | 10.47.96.0/20   |   us-east-1b       |
| bankeiro-nonprod | Private-C   | 10.47.112.0/20  |   us-east-1c       |
| bankeiro-nonprod | Secure-A    | 10.47.160.0/20  |   us-east-1a       |
| bankeiro-nonprod | Secure-B    | 10.47.176.0/20  |   us-east-1b       |
| bankeiro-nonprod | Secure-C    | 10.47.192.0/20  |   us-east-1c       |

### Peering Subnets*

| AWS Account      | Subnet Type  | Cidr            | Availabillity Zone |
| ---------------- | ------------ | --------------- | ------------------ |
| SHARED_SERVICES  | Transit-A    | 0.0.0.0/21      |   us-east-1a       |
| SHARED_SERVICES  | Transit-B    | 0.0.0.0/21      |   us-east-1b       |
| SHARED_SERVICES  | Transit-C    | 0.0.0.0/21      |   us-east-1c       |

### Peering Route Table*

| AWS Account      | Subnet Type           | Destination     | Target                  |
| ---------------- | --------------------- | --------------- | ----------------------- |
| SHARED_SERVICES  | Transit-A, B and C    | 10.37.0.0/16    | local                   |
| SHARED_SERVICES  | Transit-A, B and C    | 0.0.0.0/16      | pcx-06a3cbfa211c7e334   |
| SHARED_SERVICES  | Transit-A, B and C    | 0.0.0.0/16      | pcx-03e8d70eec61f4464   |
| SHARED_SERVICES  | Transit-A, B and C    | 0.0.0.0/16      | pcx-06977778b8a269f50   |
| SHARED_SERVICES  | Transit-A, B and C    | 0.0.0.0/16      | pcx-0932d4ad19968854d   |
| SHARED_SERVICES  | Transit-A, B and C    | 0.0.0.0/0       | igw-0eee1c16de677cd4f   |

### Peering Connection*

| AWS Account      | Connection              | Requester CIDR  | Accepter CIDR   |
| ---------------- | ----------------------- | --------------- | --------------- |
| SHARED_SERVICES  | pcx-06a3cbfa211c7e334   | 0.0.0.0/16      | 0.0.0.0/16      |
| SHARED_SERVICES  | pcx-03e8d70eec61f4464   | 0.0.0.0/16      | 0.0.0.0/16      |
| SHARED_SERVICES  | pcx-06977778b8a269f50   | 0.0.0.0/16      | 0.0.0.0/16      |
| SHARED_SERVICES  | pcx-0932d4ad19968854d   | 0.0.0.0/16      | 0.0.0.0/16      |

>Note: IP addresses that are zero means they are not yet implemented

![AWS Peering HLD](images/pagol-Peering.png)

### NACLS (Network Access Control List)

Intra subnet communications are handled by router rules and NACLs (Networking Access Control list). This is the foundations for security in depth and strong policies to deny unauthorized traffic into subnets.

By default, layer hopping is blocked between public subnets and secure subnets. It is necessary to follow the flow through each layer.

![AWS Security HLD](images/pagol-NACL.png)

## DNS

The AWS Foundation stack has multiple AWS Accounts and each one has a Route53 Hosted zone, each environment (shared-service, non production and production) will have a valid DNS (Domain Name Service) entry and a valid SSL certificated managed by ACM (AWS Cetificate Manager).

All configurations were applied using Infrastructure as Code by Terraform

| Account          | Subdomain                                                                            |
| ---------------- | ------------------------------------------------------------------------------------ |
| bankeiro-prod    | prod.bank.pagol.com.br                                                               |
| matera-prod      | prod.corebank.pagol.com.br                                                           |
| funcao-prod      | prod.funcao.pagol.com.brcom                                                          |
|-------------------------------------------------------------------------------------------------------- |
| bankeiro-nonprod | hml.bank.pagol.com.br                                                                |
| matera-nonprod   | hml.corebank.pagol.com.br                                                            |
| funcao-nonprod   | hml.funcao.pagol.com.br                                                              |
|-------------------------------------------------------------------------------------------------------- |
| shared_services  | shared.pagol.com.br                                                                  |


![AWS DNS HLD](images/pagol-DNS.png)

## VPN

The DNX ONE Well-architected Foundation requires a VPN (Virtual Private Network) connection to allow direct access to all network layers. When the connection is established, the VPN (Virtual Private Network) server will allow access to all VPCs (Virtual Private Cloud) in the environment.

The connection with the VPN (Virtual Private Network) server requires individual keys and MFA (Multi Factor Authentication). Check the VPN (Virtual Private Network) topology below for more details:

![DNX VPN HLD](images/pagol-VPN.png)

The VPN (Virtual Private Network) solution is open-source (OpenVPN) you can find more details consulting also their documentation: https://openvpn.net/community-resources/.

## Security

The DNX ONE Well-architected Foundation applies a set of IAM (Identity and Access Management) resources across the AWS accounts to apply the concept of least privilege and provide exactly the needed policy at the time for users and systems.

All configurations were applied using infrastructure-as-code using Terraform in the identity stack in this repo.

In this platform, most of the regular access to AWS cloud will be using SSO (Single Sign On) using the organisation's GSuite. 

DNX One Well-architected Foundation comes with 9 roles already available per environment, they are:

| IAM Role                                      | Description                                                                                                                              | ARN |
| --------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------- | --- |
| AdministratorAccess                           | Grants all actions for all AWS services and for all resources in the account.                                                            | `arn:aws:iam::<aws_account_id>:role/AdministratorAccess` |
| ViewOnlyAccess                                | Grants permissions to list AWS resources and basic metadata in the account across all services.                                          | `arn:aws:iam::<aws_account_id>:role/ViewOnlyAccess` |
| PowerUserAccess                               | Grants permissions to performs application development tasks and can create and configure resources and services that support AWS aware application development. | `arn:aws:iam::<aws_account_id>:role/PowerUserAccess` |
| SecurityAudit                                 | Grants permissions to monitor accounts for compliance with security requeriments.                                                        | `arn:aws:iam::<aws_account_id>:role/SecurityAudit` |
| DataScientist                                 | Grants permissions to create, manage, run queries and perform data analytics.                                                            | `arn:aws:iam::<aws_account_id>:role/DataScientist` |
| DatabaseAdministrator                         | Grants permissions to create, configure, and maintain databases..                                                                        | `arn:aws:iam::<aws_account_id>:role/DatabaseAdministrator` |
| NetworkAdministrator                          | Grants permissions to create and maintain network resources.                                                                             | `arn:aws:iam::<aws_account_id>:role/NetworkAdministrator` |
| SupportUser                                   | Grants permissions to contact AWS Support, creates support cases, and views the status of existing cases.                                | `arn:aws:iam::<aws_account_id>:role/SupportUser` |
| SystemAdministrator                           | Grants permissions to create and maintain resources across a large variety of AWS services, including AWS CloudTrail, Amazon CloudWatch. | `arn:aws:iam::<aws_account_id>:role/SystemAdministrator` |

These roles are based on the policies maintained by AWS described in this page: https://docs.aws.amazon.com/IAM/latest/UserGuide/access_policies_job-functions.html

![AWS IAM HLD](images/pagol-IAM%20Topology.drawio.png)

The ECR (Elastic Container Registry) repository is located in the AWS Shared Services Account and the High-level integration with Non production and Production accounts is shown below:

![AWS ECR HLD](images/pagol-ECR.png)

## Storage

The storage services used in your AWS environment are basically S3 (Simple Storage Service) and EFS (Elastic File System), where S3 (simple storage service) is object-based-storage used for static files and EFS is block-based-storage where one EFS (Elastic File System) volume is attached to this state for any stateful application.

![AWS Storage HLD](images/pagol-Storage.png)


## Cost Optimisation

To reduce the costs of non-production environments is possible to switch off environments temporarily, for example after working hours and switch them on again during working hours.

A standard configuration is to switch the resources off at 8 PM and restart them all at 7 AM in the next day, so during the period when no one is working cost will be reduced.

![AWS Optimisation HLD](images/pagol-Cost.png)

## Backup

The RDS (Relational Database Service) database and EFS are backed up automatically according to the backup plan for production environment. Others resources can also be assigned to a backup plan using tags.

There are no policies implemented for restoring process it can be performed through AWS console.

You can restore the RDS (Relational Database Service) database to any point in time following the retention period:

| Environment  | Retention Period |
| ------------ | -----------------|
| Dev          |  X day           |
| Staging      |  X day           |
| Production   |  X days          |


Restore procedure AWS User Guide:

https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_RestoreFromSnapshot.html.

![AWS Backup HLD](images/hld_aws_backup.jpg)


## Configuration Management

DNX pushes to reduce or eliminate Configuration Management as this AWS platform leverages immutable servers relying on docker containers. All changes are made on docker file-level and it is tracked by CI/CD (Continous Integration and Continous Delivery) pipelines pushing your application images into ECR (Elastic Container Repository).

However, if any troubleshooting is required, you can access the container servers through AWS Systems Manager, as all ECS (Elastic Container Service) nodes have the SSM agent installed and register in Systems Manager. You can find more details checking the hardening section of the user data script used to deploy the ECS (Elastic Container Service) container instances:

https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/session-manager.html.

## logs-alerts-and-audit

You can find your logs centralized on CloudWatch. This AWS service allows you to centralize the logs for all your systems, applications and services.

You can view, search for specific error codes or patterns, filter them based on specific fields or safely archive them for future analysis. 

CloudWatch allows you to view all of your logs regardless of their source, as a single, consistent stream of events ordered by time, and you can query and sort them based on other dimensions, group them by specific fields, create custom calculations with a powerful query language.

CloudWatch allows alarms to be created to monitor your applications, services and resources. These alarms can be configured to send alert messages using the SNS (Simple Notification Service).

CloudWatch can be used to create customised Dashboards allowing a quick view.

![AWS LOGS and ALARMS HLD](images/hld_aws_logs_alarms.png)

More details: https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/WhatIsCloudWatchLogs.html.

### Auditing

Your AWS events are reported to CloudTrail and will allow you to check events for up to 90 days directly from the AWS console.

You can choose to export your events to an S3 (Simple Storage Service) bucket if you want to integrate them with another solution or send your event logs to internal and external audit processes.

The DNX ONE Well Architected Foundation creates a special account called "Audit" to store these events. This account has a S3 (Simple Storage Service) bucket with "Ready Only" access ensuring that all events are stored without changes.

More details: https://docs.aws.amazon.com/awscloudtrail/latest/userguide/cloudtrail-getting-started.html.

### Billing

This module is primarily used for resource optimization. It aims for cost reduction without affecting the performance of the environment.
The billing module consists of the following resources:

- IAM (Identity and Access Management) billing role.
- AWS Budget.
- SNS Budget Alarm.
- AWS Chatbot integration to send notifications to Slack channel.

Enabling thresholds configurations for your environments if this particular value is reached an alarm will be triggered using the integration with AWS Chatbot and sending it to a Slack channel or email.

| AWS Budget Parameters   | Description                                                               |
| ---------------------   | ------------------------------------------------------------------------- |
| enable_budget           | If true, will create the AWS budget, sns and chatbot integration to slack |
| budget_ammount          | Amount in US Dollars to be controlled monthly                             |
| budget_email            | Client's email to send Budget alarms                                      |
| enable_chatbot_slack    | If true, will create aws chatbot and integrate to slack                   |
| slack_workspace_id      | Client's slack workspace id                                               |
| slack_channel_id        | Client's slack channel id                                                 |

![AWS Billing HLD](images/pagol-Billing.png)


## FAQ

#### Frequently Asked Questions

- [Server Names and IP Addresses?](#how-server-names-and-ip-addresses-are-established%3F)
- [Firewall configurations?](#firewall-configurations%3F)
- [About Docker containers IP](#about-docker-containers-ip-(internet-protocol)-addresses)
- [Subnets across AZ](#subnets-across-availability-zones)
- [What are the benefits of running multiple containers?](#what-are-the-benefits-of-running-multiple-containers)
- [What is Elastic IP](#what-is-an-elastic-ip%3F)
- [Logging my ECS cluster](#logging-my-ecs-cluster)
- [How to set up a new GitLab pipeline?](#how-to-set-up-a-new-gitlab-pipeline%3F)
- [How to set up a new Bitbucket pipeline?](#how-to-set-up-a-new-bitbucket-pipeline%3F)
- [How to set up a new Github pipeline?](#how-to-set-up-a-github-pipeline%3F)
- [How to manage my credentials ](#how-to-manage-my-credentials%3F)
- [How to get billing insights?](#how-to-get-billing-insights%3F)
- [How to set up alarms?](#how-to-set-up-alarms%3F)
- [How to add a new user?](#how-to-add-a-new-user%3F)
- [Are operating system patches updated automatically?](#are-operating-system-patches-updated-automatically%3F)
- [Are physical access controls in place AWS datacenters?](#are-physical-access-controls-in-place-aws-datacenters%3F)


## How server names and IP Addresses are established?

There are no specific names for servers in your AWS cloud, as it runs on a Docker ECS (Elastic Container Service) Cluster structure. The servers are created and destroyed automatically according to the workloads and the Load Balancer.

The server names are usually: ecs-node-"application". Related with IP addresses, there are no Elastic IPs attached to it.

## Firewall configurations?

There are no firewalls to be configured. The traffic segregation and security are done through Security Groups and Network Access Control Lists (NACLs). Refer to AWS official documentation for NACLs (Network Access Control Lists) and Security Groups: https://docs.aws.amazon.com/vpc/latest/userguide/vpc-network-acls.html - https://docs.aws.amazon.com/vpc/latest/userguide/VPC_SecurityGroups.html.


## About Docker Containers IP (Internet Protocol) addresses

The default network is called bridge network, the Docker containers get an IP (Internet Protocol) from the host machine, which is internal to that machine.
New bridges are created for each docker compose.

## What are the benefits of running multiple containers

Running multiples containers you can have rapid resource scaling achieving high scalability in your AWS cloud, as each container takes seconds to provision.

## Subnets across Availability Zones

By default, subnets can talk between each other and each subnet lives in one AZ (Availability Zone).

## What is an Elastic IP?

An Elastic IP address is a static IPv4 address designed for dynamic cloud computing. An Elastic IP address is associated with your AWS account. With an Elastic IP address, you can mask the failure of an instance or software by rapidly remapping the address to another instance in your account. It is basically a public IPv4 address, which is reachable from the internet. It can be attached to your Elastic Load Balancer and publish to the internet.

More details here: https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/elastic-ip-addresses-eip.html.

## Logging my ECS cluster

The logs are centralized using CloudWatch, you can check metrics such as CPU Utilization, Memory Utilization and GPU Reservation. Check AWS documentation for more details: https://docs.aws.amazon.com/AmazonECS/latest/developerguide/cloudwatch-metrics.html.

## How to set up a new GitLab pipeline?

GitLab uses .gitlab-ci.yml file to set your pipeline up, this file is located in the root folder of your repository. Pipelines can be complex structures, it consists of jobs and stages used to achieve continuous integration, delivery and deployment

More details: https://docs.gitlab.com/ee/ci/yaml/README.html#configuration-parameters

## How to set up a new Bitbucket pipeline?

Bitbucket uses "bitbucket-pipelines.yml" file to set your pipeline up, this file is located in the root folder of your repository. Pipelines can be complex structures, it consists of jobs and stages used to achieve continuous integration, delivery and deployment.

More details: https://support.atlassian.com/bitbucket-cloud/docs/configure-bitbucket-pipelinesyml.

## How to set up a new github pipeline?

Github uses two .yml files. The files are github-ci-apply.yml and github-ci-plan.yml. Those files are used to set your pipeline up, this file is located in the folder .github/workflows of your repository. Pipelines can be complex structures, it consists of jobs and stages used to achieve continuous integration, delivery and deployment

More details: https://docs.github.com/en/free-pro-team@latest/actions

## How to manage my credentials?

You no longer have to manage credentials in your AWS accounts as we use SSO (Single Sign On) to authenticate in your cloud environment.

## How to get billing insights?

Use Trusted Advisor for billing insights, you have also security, performance, fault tolerance and service limits metrics.

Reference: https://aws.amazon.com/premiumsupport/technology/trusted-advisor/.

## How to set up alarms?

Use Cloud Watch to set up your alarms, you have 3 alarms created by your Auto Scaling Group for each ECS (Elastic Container Service) Cluster and CloudFront, they are:

Alarm Low  - Memory Reservation
Alarm High - CPU Utilization
CloudFront - 500 errors

## How to add a new user?

Your AWS does not have IAM (Identity and Access Management) users created in your Production and Non-Production accounts, you can simply add and manage your users using your identity source.

More details: https://docs.aws.amazon.com/singlesignon/latest/userguide/what-is.html.

## Are operating system patches updated automatically?

Your AWS platform uses Amazon Linux AMI (Amazon Machine Image) and updates are provided via a pre-configured yum repository hosted in each Amazon EC2 (Elastic Compute Cloud) region. You can find more details here:

https://aws.amazon.com/amazon-linux-ami/faqs.

## Are physical access controls in place AWS datacenters?

Yes, AWS has strict and secure protocols for controlling physical access to any datacenter. You can find more details consulting this AWS compliance section: https://aws.amazon.com/compliance/data-center/controls/
