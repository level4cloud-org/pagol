# AWS Well-Architected Foundations - DNX ONE

## Cloudformation Templates (_cf folder)

Here we store cloudformation templates that are used in this foundation.

**all-accounts/identity-baseline.cf.yml**

This is a required stack to be deployed to all accounts part of this foundation (except the master account).
Contains service roles that allows this foundation to run.
Allow access to DNX as a parameter that can be enabled or disabled.

**audit/terraform-backend.cf.yml**

This stack goes into to the Shared-Services account, or optionally to the Audit account when the former is not part of the foundation.
Creates S3 bucket for Terraform to store state files.

**_optional/all-accounts/identity-account-roles.cf.yml**

Creates job function roles that trust an Identity Provider previously deployed to the account.
This stack is optional and applies to all accounts that desire to have the job function roles.

**_optional/master/cloudtrail-alarms.cf.yml**

Creates CloudTrail alarms based on CloudWatch Logs Group configured to receive logs from CloudTrail.
Use this stack when setting up CloudTrail for the whole Organization in the Master account.
This stack applies to the Master account only.

## Documentation (_docs folder)

This folder contains a README.md file with the documentation for this Foundation.

## Stacks

The correct order execution is as below.

- [audit](audit/README.md)
- [baseline](baseline/README.md)
- [identity](identity/README.md)
- [platform](platform/README.md)
- [kubernetes](kubernetes/README.md)