resource "aws_eip" "sftp" {
  count = var.endpoint_details == "VPC" ? 1 : 0
  domain  = "vpc"
}
