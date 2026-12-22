
resource "aws_iam_user" "codecommit_all_repos" {
  count = var.connection_arn == "" ? 1 : 0
  name  = "codecommit-infra-${var.org_name}"
}

resource "aws_iam_policy" "codecommit_common" {
  count  = var.connection_arn == "" ? 1 : 0
  name   = "codecommit-infra-${var.org_name}"
  policy = data.aws_iam_policy_document.codecommit_common[0].json
}

data "aws_iam_policy_document" "codecommit_common" {
  count = var.connection_arn == "" ? 1 : 0
  statement {
    sid = "1"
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
resource "aws_iam_user_policy" "codecommit_all_repos" {
  count       = var.connection_arn == "" ? 1 : 0
  name_prefix = "codecommit-"
  user        = aws_iam_user.codecommit_all_repos[0].name
  policy      = data.aws_iam_policy_document.codecommit_all_repos[0].json
}

data "aws_iam_policy_document" "codecommit_all_repos" {
  count = var.connection_arn == "" ? 1 : 0
  statement {
    sid = "1"
    actions = [
      "codecommit:*"
    ]
    resources = aws_codecommit_repository.repo.*.arn
  }
}
resource "aws_iam_user_policy_attachment" "codecommit_all_repos_common" {
  count      = var.connection_arn == "" ? 1 : 0
  user       = aws_iam_user.codecommit_all_repos[0].name
  policy_arn = aws_iam_policy.codecommit_common[0].arn
}
