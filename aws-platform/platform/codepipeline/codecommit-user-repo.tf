resource "aws_iam_user" "codecommit_repo" {
  count = var.connection_arn == "" ? length(var.repositories) : 0
  name  = "codecommit-${var.repositories[count.index].name}"
}

data "aws_iam_policy_document" "codecommit_repo" {
  count = var.connection_arn == "" ? length(var.repositories) : 0
  statement {
    sid = "1"
    actions = [
      "codecommit:*"
    ]
    resources = [aws_codecommit_repository.repo[count.index].arn]
  }
}

resource "aws_iam_user_policy_attachment" "codecommit_repo_common" {
  count      = var.connection_arn == "" ? length(var.repositories) : 0
  user       = aws_iam_user.codecommit_repo[count.index].name
  policy_arn = aws_iam_policy.codecommit_common[0].arn
}

resource "aws_iam_user_policy" "codecommit_repo" {
  count       = var.connection_arn == "" ? length(var.repositories) : 0
  name_prefix = "codecommit-"
  user        = aws_iam_user.codecommit_repo[count.index].name
  policy      = data.aws_iam_policy_document.codecommit_repo[count.index].json
}
