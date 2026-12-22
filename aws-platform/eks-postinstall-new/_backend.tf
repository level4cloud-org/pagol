terraform {
  backend "s3" {
    bucket  = "pagol-terraform-backend"
    key     = "eks-postinstall"
    region  = "us-east-1"
    encrypt = true
    role_arn  = "arn:aws:iam::839318532592:role/InfraDeployAccess" # shared-services role
  }
}
