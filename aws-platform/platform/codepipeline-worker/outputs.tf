output "codecommit_repo_arn" {
  value = aws_codecommit_repository.repo[0].arn
}
