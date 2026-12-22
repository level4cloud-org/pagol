output "codecommit_repo_arn" {
  value = try(aws_codecommit_repository.repo[0].arn, "")
}
