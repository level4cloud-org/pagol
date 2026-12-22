output "key_arn" {
  description = "EBS KMS Key ARN."
  value       = aws_kms_key.eks_ebs.arn
}