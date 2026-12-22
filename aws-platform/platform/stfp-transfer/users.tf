resource "aws_transfer_user" "user" {
  for_each = { for user in var.users: user.name => user}
  server_id = aws_transfer_server.server.id
  user_name = each.value.name
  role      = aws_iam_role.sftp_user_role[each.value.name].arn

  home_directory_type = try(each.value.home_directory_type, "LOGICAL")
  dynamic home_directory_mappings {
    for_each = {for directory_mapping in each.value.home_directory_mappings: directory_mapping.name => directory_mapping}
    iterator = mapping
    content {
    entry  = mapping.value.entry #"/test.pdf"
    target = mapping.value.target #"/bucket3/test-path/tftestuser.pdf"
    }
  }

}

################### IAM ROLE POLICIES #################################

resource "aws_iam_role" "sftp_user_role" {
  for_each = { for user in var.users: user.name => user}
  name = "sftp-transfer-${each.value.name}-iam-role"

  assume_role_policy = <<EOF
{
    "Version": "2012-10-17",
    "Statement": [
        {
        "Effect": "Allow",
        "Principal": {
            "Service": "transfer.amazonaws.com"
        },
        "Action": "sts:AssumeRole"
        }
    ]
}
EOF
}

resource "aws_iam_role_policy" "stfp_user_policy" {
  for_each = { for user in var.users: user.name => user}
  name = "tf-transfer-user-iam-policy"
  role = aws_iam_role.sftp_user_role[each.value.name].id

  policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": ${jsonencode(each.value.policies)}
}
POLICY
}

resource "aws_transfer_ssh_key" "default" {
  for_each = { for user in var.users: user.name => user}

  server_id = aws_transfer_server.server.id

  user_name = each.value.name
  body      = each.value.public_key

  depends_on = [
    aws_transfer_user.user[0]
  ]
}