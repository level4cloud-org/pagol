terraform {
  backend "s3" {
    bucket  = "pagol-terraform-backend"
    key     = "platform-databases"
    region  = "us-east-1"
    encrypt = true
    # dynamodb_table = "terraform-lock"
    role_arn = "arn:aws:iam::839318532592:role/InfraDeployAccess" # shared-services role
  }
}
