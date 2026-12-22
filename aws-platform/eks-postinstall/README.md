# EKS-Postinstall Terraform Stack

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