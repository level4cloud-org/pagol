resource "aws_iam_user" "worker_codecommit_all_repos" {
  count = local.workspace.worker_codecommit_user.enabled ? 1 : 0
  name  = "codecommit-worker-${local.workspace.org_name}"
}

resource "aws_iam_policy" "worker_codecommit_common" {
  count  = local.workspace.worker_codecommit_user.enabled ? 1 : 0
  name   = "codecommit-worker-${local.workspace.org_name}"
  policy = data.aws_iam_policy_document.worker_codecommit_common[0].json
}

data "aws_iam_policy_document" "worker_codecommit_common" {
  count = local.workspace.worker_codecommit_user.enabled ? 1 : 0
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

resource "aws_iam_user_policy" "worker_codecommit_all_repos" {
  count       = local.workspace.worker_codecommit_user.enabled ? 1 : 0
  name_prefix = "codecommit-worker-"
  user        = aws_iam_user.worker_codecommit_all_repos[0].name
  policy      = data.aws_iam_policy_document.worker_codecommit_all_repos[0].json
}

data "aws_iam_policy_document" "worker_codecommit_all_repos" {
  count = local.workspace.worker_codecommit_user.enabled ? 1 : 0
  statement {
    sid = "1"
    actions = [
      "codecommit:*"
    ]
    resources = [
      for repo in module.codepipeline_workers : repo.codecommit_repo_arn
    ]
  }
}

resource "aws_iam_user_policy_attachment" "worker_codecommit_all_repos_common" {
  count      = local.workspace.worker_codecommit_user.enabled ? 1 : 0
  user       = aws_iam_user.worker_codecommit_all_repos[0].name
  policy_arn = aws_iam_policy.worker_codecommit_common[0].arn
}
