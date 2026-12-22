resource "aws_kms_key" "ecr_key" {
  description = "ecr"
  enable_key_rotation = true
}

resource "aws_kms_alias" "ecr_alias" {
  name          = "alias/ecr"
  target_key_id = aws_kms_key.ecr_key.key_id
}

module "ecr_repository" {
  for_each = { for repository in local.workspace.ecr.repositories : repository.name => repository }
  source   = "git::https://github.com/DNXLabs/terraform-aws-ecr.git?ref=2.3.2"

  name           = each.value.name
  trust_accounts = try(local.workspace.ecr.trust_account_ids, [])
  kms_key_arn    = aws_kms_key.ecr_key.arn
#   lifecycle_policy = <<EOF
# {
#   "rules": [
#     {
#       "rulePriority": 1,
#       "description": "remove image older than 1 year",
#       "selection": {
#         "tagStatus": "any",
#         "countType": "sinceImagePushed",
#         "countUnit": "days",
#         "countNumber": 365
#       },
#       "action": {
#         "type": "expire"
#       }
#     }
#   ]
# }
# EOF
}