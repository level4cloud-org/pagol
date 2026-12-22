# Identity Terraform Stack

This stack manages the IAM roles for all accounts.

This stack requires the cloudformation stack to be deployed first: `cf-templates/identity-baseline.cf.yml`

## Configuration Variables

All configuration is loaded from the file `one.yaml` by the file `_settings.tf`.

Variables can change per workspace, to access a variable in your .tf file, set at `one.yaml` under all workspaces and use: `local.workspace.my_variable`

Variables that are common to all workspaces can be set at `_settings.tf`.

## Resources

- IAM Roles

## Workspaces

- root
- audit
- shared-services
- bankeiro-dev
- bankeiro-nonprod
- bankeiro-prod
- apps-dev
- apps-nonprod
- apps-prod
- matera-nonprod
- matera-prod
- funcao-nonprod
- funcao-prod
- antecipacao-dev
- antecipacao-nonprod
- antecipacao-prod
- credito-nonprod

## Deploying

### 1. Export Workspace

1. root:                    `export WORKSPACE=root`
2. audit:                   `export WORKSPACE=audit`
3. shared-services:         `export WORKSPACE=shared-services`
4. bankeiro-dev:            `export WORKSPACE=bankeiro-dev`
5. bankeiro-nonprod:        `export WORKSPACE=bankeiro-nonprod`
6. bankeiro-prod:           `export WORKSPACE=bankeiro-prod`
7. apps-dev:                `export WORKSPACE=apps-dev`
8. apps-nonprod:            `export WORKSPACE=apps-nonprod`
9. apps-prod:               `export WORKSPACE=apps-prod`
10. matera-nonprod:         `export WORKSPACE=matera-nonprod`
11. matera-prod:            `export WORKSPACE=matera-prod`
12. funcao-nonprod:         `export WORKSPACE=funcao-nonprod`
13. funcao-prod:            `export WORKSPACE=funcao-prod`
14. antecipacao-dev:        `export WORKSPACE=antecipacao-dev`
15. antecipacao-nonprod:    `export WORKSPACE=antecipacao-nonprod`
16. antecipacao-prod:       `export WORKSPACE=antecipacao-prod`
17. credito-nonprod:        `export WORKSPACE=credito-nonprod`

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