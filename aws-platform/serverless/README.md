# Platform Terraform Stack

This stack manages the creation of serverless resources.

## Configuration Variables

All configuration is loaded from the file `one.yaml` by the file `_settings.tf`.

Variables can change per workspace, to access a variable in your .tf file, set at `one.yaml` under all workspaces and use: `local.workspace.my_variable`

Variables that are common to all workspaces can be set at `_settings.tf`.

## Resources

- IAM Roles

## Workspaces

- shared-services-us-east-1-default
- bankeiro-dev-us-east-1-dev
- bankeiro-nonprod-us-east-1-hml
- bankeiro-prod-us-east-1-prod
- apps-dev-us-east-1-dev
- apps-nonprod-us-east-1-hml
- apps-prod-us-east-1-prod
- matera-prod-us-east-1-prod
- funcao-nonprod-us-east-1-hml
- funcao-prod-us-east-1-prod
- antecipacao-dev-us-east-1-dev
- antecipacao-nonprod-us-east-1-hml
- antecipacao-prod-us-east-1-prod

## Deploying

### 1. Export Workspace

01. shared-services:         `export WORKSPACE=shared-services-us-east-1-default`
02. bankeiro-dev:            `export WORKSPACE=bankeiro-dev-us-east-1-dev`
03. bankeiro-nonprod:        `export WORKSPACE=bankeiro-nonprod-us-east-1-hml`
04. bankeiro-prod:           `export WORKSPACE=bankeiro-prod-us-east-1-prod`
05. apps-dev:                `export WORKSPACE=apps-dev-us-east-1-dev`
06. apps-nonprod:            `export WORKSPACE=apps-nonprod-us-east-1-hml`
07. apps-prod:               `export WORKSPACE=apps-prod-us-east-1-prod`
08. antecipacao-dev:         `export WORKSPACE=antecipacao-dev-us-east-1-dev`
09. antecipacao-nonprod:     `export WORKSPACE=antecipacao-nonprod-us-east-1-hml`
10. antecipacao-prod:        `export WORKSPACE=antecipacao-prod-us-east-1-prod`
11. sistemas-pagamento-dev:  `export WORKSPACE=sistemas-pagamento-dev-us-east-1`
12. sistemas-pagamento-hml:  `export WORKSPACE=sistemas-pagamento-hml-us-east-1`
13. sistemas-pagamento-prod: `export WORKSPACE=sistemas-pagamento-prod-us-east-1`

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
```