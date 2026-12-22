resource "aws_kms_key" "logging" {
  description         = "KMS for logging buckets: access-elb-${var.env} and access-logging-${var.env}"
  enable_key_rotation = true
}

resource "aws_kms_alias" "logging" {
  name           = "alias/bucket-logging"
  target_key_id  = aws_kms_key.logging.key_id
}