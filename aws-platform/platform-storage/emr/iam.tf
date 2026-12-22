# data "aws_partition" "current" {}

# data "aws_iam_policy_document" "assume_role_emr" {
#   statement {
#     effect = "Allow"

#     principals {
#       type        = "Service"
#       identifiers = ["elasticmapreduce.amazonaws.com", "application-autoscaling.amazonaws.com"]
#     }

#     actions = ["sts:AssumeRole"]
#   }
# }
# resource "aws_iam_role" "emr" {
#   name_prefix        = var.name
#   assume_role_policy = data.aws_iam_policy_document.assume_role_emr.json
# }

# resource "aws_iam_policy" "emr" {
#     name_prefix = var.name 
#     policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [
#       {
#         Action = [
#           "kms:Decrypt",
#           "kms:Encrypt",
#           "kms:GenerateDataKey"
#         ]
#         Effect   = "Allow"
#         Resource = "${var.kms_master_key_id}"
#       },
#       {
#         Action = [
#           "s3:PutObject",
#           "s3:PutObjectAcl",
#           "s3:GetObject",
#           "s3:GetObjectAcl",
#           "s3:DeleteObject"
#         ]
#         Effect   = "Allow"
#         Resource = "${aws_s3_bucket.emr.arn}/*"
#       },
#       {
#         Action = [
#           "s3:ListBucket",
#           "s3:GetBucketLocation"
#         ]
#         Effect   = "Allow"
#         Resource = "${aws_s3_bucket.emr.arn}"
#       }             
#     ]
#   })

# }

# resource "aws_iam_role_policy_attachment" "emr" {

#   role       = aws_iam_role.emr.name
#   policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/service-role/AmazonElasticMapReduceRole"
# }

# resource "aws_iam_role_policy_attachment" "emr_kms_s3" {

#   role       = aws_iam_role.emr.name
#   policy_arn = aws_iam_policy.emr.arn
# }