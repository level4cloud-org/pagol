resource "aws_sns_topic" "hml_event_sns" {
  name = "hml-sns-event-hub"
}

resource "aws_sns_topic" "hml_blue_event_sns" {
  name = "hml-blue-sns-event-hub"
}

resource "aws_sns_topic" "prod_event_sns" {
  name = "prod-sns-event-hub"
}

resource "aws_sns_topic" "dev_event_sns" {
  name = "dev-sns-event-hub"
}

resource "aws_sns_topic_policy" "hml_event_sns_policy" {
  arn = aws_sns_topic.hml_event_sns.arn

  policy = data.aws_iam_policy_document.hml_sns_topic_policy.json
}

resource "aws_sns_topic_policy" "hml_blue_event_sns_policy" {
  arn = aws_sns_topic.hml_blue_event_sns.arn

  policy = data.aws_iam_policy_document.hml_blue_sns_topic_policy.json
}

resource "aws_sns_topic_policy" "prod_event_sns_policy" {
  arn = aws_sns_topic.prod_event_sns.arn

  policy = data.aws_iam_policy_document.prod_sns_topic_policy.json
}

resource "aws_sns_topic_policy" "dev_event_sns_policy" {
  arn = aws_sns_topic.dev_event_sns.arn

  policy = data.aws_iam_policy_document.dev_sns_topic_policy.json
}

data "aws_iam_policy_document" "hml_sns_topic_policy" {
  statement {
    sid = "PublishingPermissions"

    actions = [
      "SNS:Publish"
    ]

    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }

    resources = [
      aws_sns_topic.hml_event_sns.arn,
    ]
  }

  statement {
    sid = "__default_statement_ID"

    actions = [
      "SNS:Subscribe",
      "SNS:SetTopicAttributes",
      "SNS:RemovePermission",
      "SNS:Receive",
      "SNS:Publish",
      "SNS:ListSubscriptionsByTopic",
      "SNS:GetTopicAttributes",
      "SNS:DeleteTopic",
      "SNS:AddPermission",
    ]

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceOwner"

      values = [
        var.aws_account_id,
      ]
    }

    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["*"]
    }

    resources = [
      aws_sns_topic.hml_event_sns.arn,
    ]
  }

  statement {
    sid = "allow_all_accounts_from_organization_to_subscribe"

    actions = [
      "SNS:Subscribe"
    ]

    condition {
      test     = "StringEquals"
      variable = "aws:PrincipalOrgID"

      values = [
        var.org_id,
      ]
    }

    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["*"]
    }

    resources = [
      aws_sns_topic.hml_event_sns.arn,
    ]
  }
}

data "aws_iam_policy_document" "hml_blue_sns_topic_policy" {
  statement {
    sid = "PublishingPermissions"

    actions = [
      "SNS:Publish"
    ]

    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }

    resources = [
      aws_sns_topic.hml_blue_event_sns.arn,
    ]
  }

  statement {
    sid = "__default_statement_ID"

    actions = [
      "SNS:Subscribe",
      "SNS:SetTopicAttributes",
      "SNS:RemovePermission",
      "SNS:Receive",
      "SNS:Publish",
      "SNS:ListSubscriptionsByTopic",
      "SNS:GetTopicAttributes",
      "SNS:DeleteTopic",
      "SNS:AddPermission",
    ]

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceOwner"

      values = [
        var.aws_account_id,
      ]
    }

    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["*"]
    }

    resources = [
      aws_sns_topic.hml_blue_event_sns.arn,
    ]
  }

  statement {
    sid = "allow_all_accounts_from_organization_to_subscribe"

    actions = [
      "SNS:Subscribe"
    ]

    condition {
      test     = "StringEquals"
      variable = "aws:PrincipalOrgID"

      values = [
        var.org_id,
      ]
    }

    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["*"]
    }

    resources = [
      aws_sns_topic.hml_blue_event_sns.arn,
    ]
  }
}

data "aws_iam_policy_document" "prod_sns_topic_policy" {
  statement {
    sid = "PublishingPermissions"

    actions = [
      "SNS:Publish"
    ]

    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }

    resources = [
      aws_sns_topic.prod_event_sns.arn,
    ]
  }

  statement {
    sid = "__default_statement_ID"

    actions = [
      "SNS:Subscribe",
      "SNS:SetTopicAttributes",
      "SNS:RemovePermission",
      "SNS:Receive",
      "SNS:Publish",
      "SNS:ListSubscriptionsByTopic",
      "SNS:GetTopicAttributes",
      "SNS:DeleteTopic",
      "SNS:AddPermission",
    ]

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceOwner"

      values = [
        var.aws_account_id,
      ]
    }

    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["*"]
    }

    resources = [
      aws_sns_topic.prod_event_sns.arn,
    ]
  }

  statement {
    sid = "allow_all_accounts_from_organization_to_subscribe"

    actions = [
      "SNS:Subscribe"
    ]

    condition {
      test     = "StringEquals"
      variable = "aws:PrincipalOrgID"

      values = [
        var.org_id,
      ]
    }

    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["*"]
    }

    resources = [
      aws_sns_topic.prod_event_sns.arn,
    ]
  }
}

data "aws_iam_policy_document" "dev_sns_topic_policy" {
  statement {
    sid = "PublishingPermissions"

    actions = [
      "SNS:Publish"
    ]

    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }

    resources = [
      aws_sns_topic.dev_event_sns.arn,
    ]
  }

  statement {
    sid = "__default_statement_ID"

    actions = [
      "SNS:Subscribe",
      "SNS:SetTopicAttributes",
      "SNS:RemovePermission",
      "SNS:Receive",
      "SNS:Publish",
      "SNS:ListSubscriptionsByTopic",
      "SNS:GetTopicAttributes",
      "SNS:DeleteTopic",
      "SNS:AddPermission",
    ]

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceOwner"

      values = [
        var.aws_account_id,
      ]
    }

    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["*"]
    }

    resources = [
      aws_sns_topic.dev_event_sns.arn,
    ]
  }

  statement {
    sid = "allow_all_accounts_from_organization_to_subscribe"

    actions = [
      "SNS:Subscribe"
    ]

    condition {
      test     = "StringEquals"
      variable = "aws:PrincipalOrgID"

      values = [
        var.org_id,
      ]
    }

    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["*"]
    }

    resources = [
      aws_sns_topic.dev_event_sns.arn,
    ]
  }
}