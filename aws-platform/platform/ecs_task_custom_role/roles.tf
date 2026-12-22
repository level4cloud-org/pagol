data "aws_iam_policy_document" "task_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = [var.trusted_services]
    }

    dynamic "principals" {
      for_each = (var.trusted_accounts != "") ? [1] : []

      content{
      type        = "AWS"
      identifiers = [var.trusted_accounts]
      }
   }
  }
}

resource "aws_iam_role" "ecs_task_custom" {
  name = "ecs-task-${var.environment_name}-${var.ecs_name}-${var.region}-${var.app.name}"
  assume_role_policy = data.aws_iam_policy_document.task_assume_role_policy.json

  lifecycle {
    ignore_changes = [assume_role_policy]
  }
}

resource "aws_iam_role_policy_attachment" "ecs_task_custom" {
  role       = aws_iam_role.ecs_task_custom.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role_policy" "ssm_policy" {
  for_each = { for policy in var.app.custom_roles.policies : policy.name => policy }
  name     = "${each.value.name}-${var.app.name}"
  role     = aws_iam_role.ecs_task_custom.name

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": ${jsonencode(each.value.actions)},
      "Resource": ${jsonencode(each.value.resources)}
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "ecs_managed_policies" {
  count      = length(try(var.app.custom_roles.managed_policies,[]))
  role       = aws_iam_role.ecs_task_custom.name
  policy_arn = element(var.app.custom_roles.managed_policies,count.index)
}


output "role_arn" {
  value = aws_iam_role.ecs_task_custom.arn
}