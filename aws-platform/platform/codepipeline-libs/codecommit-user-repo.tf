resource "aws_iam_user" "codecommit_repo" {
  count = var.connection_arn == "" ? 1 : 0
  name  = "codecommit-${var.codecommit_repo}"
}

data "aws_iam_policy_document" "codecommit_repo" {
  count = var.connection_arn == "" ? 1 : 0
  statement {
    sid = "1"
    actions = [
      "codecommit:*"
    ]
    resources = [aws_codecommit_repository.repo[0].arn]
  }
  statement {
    sid = "2"
    actions = [
      "codecommit:ListRepositoriesForApprovalRuleTemplate",
      "codecommit:CreateApprovalRuleTemplate",
      "codecommit:UpdateApprovalRuleTemplateName",
      "codecommit:GetApprovalRuleTemplate",
      "codecommit:ListApprovalRuleTemplates",
      "codecommit:DeleteApprovalRuleTemplate",
      "codecommit:ListRepositories",
      "codecommit:UpdateApprovalRuleTemplateContent",
      "codecommit:UpdateApprovalRuleTemplateDescription",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_user_policy" "codecommit_repo" {
  count       = var.connection_arn == "" ? 1 : 0
  name_prefix = "codecommit-"
  user        = aws_iam_user.codecommit_repo[0].name
  policy      = data.aws_iam_policy_document.codecommit_repo[0].json
}
