# Baseline Terraform Stack

This stack creates the baseline resources for this account. Mostly related to account governance and compliance.

## Configuration Variables

All configuration is loaded from the file `one.yaml` by the file `_settings.tf`.

Variables can change per workspace, to access a variable in your .tf file, set at `one.yaml` under all workspaces and use: `local.workspace.my_variable`

Variables that are common to all workspaces can be set at `_settings.tf`.

## Resources

- AWS Config
- Security Hub
- Cloudtrail
- Cloudtrail Logs
- Cloudtrail Alarms

## Workspaces

- audit-us-east-1-default
- shared-us-east-1-default
- bankeiro-dev-us-east-1-default
- bankeiro-nonprod-us-east-1-default
- bankeiro-prod-us-east-1-default
- apps-dev-us-east-1-default
- apps-nonprod-us-east-1-default
- apps-prod-us-east-1-default
- matera-nonprod-us-east-1-default
- matera-prod-us-east-1-default
- funcao-nonprod-us-east-1-default
- funcao-prod-us-east-1-default
- antecipacao-dev-us-east-1-default
- antecipacao-nonprod-us-east-1-default
- antecipacao-prod-us-east-1-default
- credito-nonprod-us-east-1-default

## Deploying

### 1. Export Workspace

1. audit:                   `export WORKSPACE=audit-us-east-1-default`
2. shared-services:         `export WORKSPACE=shared-services-us-east-1-default`
3. bankeiro-dev:            `export WORKSPACE=bankeiro-dev-us-east-1-default`
4. bankeiro-nonprod:        `export WORKSPACE=bankeiro-nonprod-us-east-1-default`
5. bankeiro-prod:           `export WORKSPACE=bankeiro-prod-us-east-1-default`
6. apps-dev:                `export WORKSPACE=apps-dev-us-east-1-default`
7. apps-nonprod:            `export WORKSPACE=apps-nonprod-us-east-1-default`
8. apps-prod:               `export WORKSPACE=apps-prod-us-east-1-default`
9. matera-nonprod:          `export WORKSPACE=matera-nonprod-us-east-1-default`
10. matera-prod:            `export WORKSPACE=matera-prod-us-east-1-default`
11. funcao-nonprod:         `export WORKSPACE=funcao-nonprod-us-east-1-default`
12. funcao-prod:            `export WORKSPACE=funcao-prod-us-east-1-default`
13. antecipacao-dev:        `export WORKSPACE=antecipacao-dev-us-east-1-default`
14. antecipacao-nonprod:    `export WORKSPACE=antecipacao-nonprod-us-east-1-default`
15. antecipacao-prod:       `export WORKSPACE=antecipacao-prod-us-east-1-default`
16. credito-nonprod:        `export WORKSPACE=credito-nonprod-us-east-1-default`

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

### Other operations supported
Enter a shell with AWS credentials and terraform:
```
make shell

# common commands to run inside the shell:

# check your AWS creds by running:
aws sts get-caller-identity

# list terraform state with:
terraform state list

# import a terraform resource:
terraform import aws_guardduty_detector.member[0] 00b00fd5aecc0ab60a708659477e9617
```