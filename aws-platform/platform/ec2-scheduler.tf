module "ec2_scheduler" {
  for_each    = { for ec2 in local.workspace.ec2 : ec2.name => ec2 if try(ec2.shutdown_schedule.enabled, false) }
  source      = "./ec2-scheduler"
  name        = each.value.name
  cron_start  = each.value.shutdown_schedule.cron_start
  cron_stop   = each.value.shutdown_schedule.cron_stop
  ec2_id      = module.ec2-windows[each.key].ec2_id
  event_role  = aws_iam_role.ec2_scheduler_event.arn
  ssm_role    = aws_iam_role.ec2_scheduler_ssm_automation.arn
  aws_region  = local.workspace.aws_region
}

module "external_ec2_shutdown_cheduler" {
  for_each    = { for ec2 in local.workspace.external_ec2_shutdown_scheduler : ec2.name => ec2 if try(ec2.enabled, false)}
  source      = "./ec2-scheduler"
  name        = each.value.name
  cron_start  = each.value.cron_start
  cron_stop   = each.value.cron_stop
  ec2_id      = each.value.ec2_id
  event_role  = aws_iam_role.ec2_scheduler_event.arn
  ssm_role    = aws_iam_role.ec2_scheduler_ssm_automation.arn
  aws_region  = local.workspace.aws_region
}

## ROLE FOR EC2 SCHEDULER
data "aws_iam_policy_document" "ec2_scheduler_event" {
  statement {
    effect    = "Allow"
    actions   = ["ssm:StartAutomationExecution"]
    resources = ["*"]
  }
  statement {
    effect    = "Allow"
    actions   = ["iam:PassRole"]
    resources = [aws_iam_role.ec2_scheduler_ssm_automation.arn]
  }
}

data "aws_iam_policy_document" "ec2_scheduler_event_trust" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "ec2_scheduler_event" {
  name               = "ec2-scheduler-event-role-old"
  assume_role_policy = data.aws_iam_policy_document.ec2_scheduler_event_trust.json
}

resource "aws_iam_role_policy" "ec2_scheduler_event" {
  name   = "ec2-scheduler-policy"
  policy = data.aws_iam_policy_document.ec2_scheduler_event.json
  role   = aws_iam_role.ec2_scheduler_event.name
}


data "aws_iam_policy_document" "ec2_scheduler_ssm_automation_trust" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ssm.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "ec2_scheduler_ssm_automation" {
  name               = "ec2-scheduler-ssm-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_scheduler_ssm_automation_trust.json
}

resource "aws_iam_role_policy" "ec2_scheduler_ssm_automation" {
  name   = "ec2-scheduler-ssm-policy"
  role   = aws_iam_role.ec2_scheduler_ssm_automation.name
  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "ec2:Describe*",
        "ec2:Stop*",
        "ec2:Start*",
        "ec2:DescribeInstanceStatus"
      ],
      "Resource": [
        "*"
      ]
    }
  ]
}
EOF

}

resource "aws_iam_role_policy_attachment" "ssm_automation" {
  role       = aws_iam_role.ec2_scheduler_ssm_automation.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonSSMAutomationRole"
}