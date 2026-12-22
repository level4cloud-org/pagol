data "terraform_remote_state" "platform" {
  backend = "s3"

  config = {
    key    = "env:/${terraform.workspace}/platform"
    bucket = "${local.configuration.organization_name}-terraform-backend"
    region = "${local.configuration.bucket_backend_region}"
    role_arn = "arn:aws:iam::${local.configuration.shared_account_id}:role/InfraDeployAccess" # shared-services role
  }
}
