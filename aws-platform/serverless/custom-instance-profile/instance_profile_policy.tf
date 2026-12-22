
resource "aws_iam_instance_profile" "instance_profile" {
  name = var.name
  role = aws_iam_role.custom.name
}

resource "aws_iam_role" "custom" {
  #name_prefix        = var.is_name_prefix ? var.name : null
  name               = var.name
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": ${jsonencode(var.policy_assume)}
}
EOF
}

resource "aws_iam_role_policy" "custom" {
  name_prefix = var.is_name_prefix ? var.name : null
  name        = var.is_name_prefix ? null : var.name
  role        = aws_iam_role.custom.name
  policy      = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": ${jsonencode(var.policies_permissions)}
}
POLICY
}

resource "aws_iam_role_policy_attachment" "managed" {
  count      = length(var.managed_policies)
  role       = aws_iam_role.custom.name
  policy_arn = var.managed_policies[count.index]
}


