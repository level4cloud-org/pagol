resource "aws_iam_role" "ec2_scheduler_automation_role" {
  name = "ec2-scheduler-automation-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "ssm.amazonaws.com"
        }
      },
    ]
  })

  inline_policy {
    name = "ec2-scheduler-automation-policy"

    policy = jsonencode({
      Version = "2012-10-17"
      Statement = [
        {
          Effect = "Allow"
          Action = [
            "ec2:Describe*",
            "ec2:Stop*",
            "ec2:Start*",
            "ec2:DescribeInstanceStatus"
          ]
          Resource = "*"
        }
      ]
    })
  }

  managed_policy_arns = [
    "arn:aws:iam::aws:policy/service-role/AmazonSSMAutomationRole"
  ]
}

resource "aws_iam_role" "ec2_scheduler_event_role" {
  name = "ec2-scheduler-event-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "events.amazonaws.com"
        }
      },
    ]
  })

  inline_policy {
    name = "ec2-scheduler-event-policy"

    policy = jsonencode({
      Version = "2012-10-17"
      Statement = [
        {
          Effect   = "Allow"
          Action   = ["ssm:StartAutomationExecution"]
          Resource = "*"
        },
        {
          Effect   = "Allow"
          Action   = ["iam:PassRole"]
          Resource = "${aws_iam_role.ec2_scheduler_automation_role.arn}"
        }
      ]
    })
  }
}