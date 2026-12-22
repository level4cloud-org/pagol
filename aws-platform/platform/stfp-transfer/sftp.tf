resource "aws_transfer_server" "server" {

  identity_provider_type = var.identity_provider_type
  protocols              = var.protocols
  domain                 = var.domain
  endpoint_type          = var.endpoint_details == [] ? "PUBLIC" : "VPC"
  force_destroy          = var.force_destroy #all users should be deleted so that the Server can be destroyed without error.
  security_policy_name   = var.security_policy_name
  logging_role           = join("", aws_iam_role.logging[*].arn)
    

  dynamic "endpoint_details" {
    for_each = try(var.endpoint_details, [])
    iterator = endpoint
    content {
      address_allocation_ids = aws_eip.sftp.*.id
      security_group_ids     = aws_security_group.sftp.*.id
      subnet_ids             = var.public_subnet_ids
      vpc_id                 = var.vpc_id
    }
  }

}