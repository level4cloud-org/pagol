data "aws_iam_policy_document" "logging" {
  count = var.logging_enabled ? 1 : 0

  statement {
    sid    = "CloudWatchAccess"
    effect = "Allow"

    actions = [
      "logs:DescribeLogStreams",
      "logs:PutLogEvents",
      "logs:CreateLogStream",
      "logs:CreateLogGroup",
    ]
    resources = ["*"]
  }
}


data "aws_iam_policy_document" "assume_role_policy" {
  count = var.logging_enabled ? 1 : 0

  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["transfer.amazonaws.com"]
    }
  }
}


resource "aws_iam_policy" "logging" {
  count = var.logging_enabled ? 1 : 0
  name   = "SFTPLoggingPolicy"
  policy = join("", data.aws_iam_policy_document.logging[*].json)

}
resource "aws_iam_role" "logging" {
  count = var.logging_enabled ? 1 : 0

  name                = "SFTPLoggingRole"
  assume_role_policy  = join("", data.aws_iam_policy_document.assume_role_policy[*].json)
  managed_policy_arns = [join("", aws_iam_policy.logging[*].arn)]

}