data "aws_caller_identity" "current" {}


resource "aws_cloudwatch_log_group" "name" {
  name              = "/aws/lambda/${var.function_name}"
  retention_in_days = var.retention_log_days
}

resource "aws_iam_role" "lambda" {
  name               = "lambda-${var.function_name}"
  assume_role_policy = <<POLICY
{
   "Version": "2012-10-17",
   "Statement": [
       {
           "Action": "sts:AssumeRole",
           "Principal": {
               "Service": ${jsonencode(var.service_principals)}
           },
           "Effect": "Allow"
       }
   ]
}
 POLICY  
}


resource "aws_iam_policy" "lambda_default" {
  name = "policy-default-${var.function_name}"
  policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": [
        "logs:CreateLogStream",
        "logs:PutLogEvents",
        "logs:CreateLogGroup"
      ],
      "Resource": [
        "arn:aws:logs:${var.region}:${data.aws_caller_identity.current.account_id}:log-group:/aws/lambda/${var.function_name}:*"
      ],
      "Effect": "Allow"
    }
  ]
}
POLICY
}

resource "aws_iam_role_policy_attachment" "default" {
  role = aws_iam_role.lambda.name
  policy_arn = aws_iam_policy.lambda_default.arn
  
}



resource "aws_iam_policy" "lambda_custom" {
  count = length(var.policies_permissions) > 0 ? 1 : 0
  name = "policy-custom-${var.function_name}"
  policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": ${jsonencode(var.policies_permissions)}
}
POLICY
}

resource "aws_iam_role_policy_attachment" "lambda_custom" {
  count = length(var.policies_permissions) > 0 ? 1 : 0  
  policy_arn = aws_iam_policy.lambda_custom[0].arn
  role = aws_iam_role.lambda.name
}


data "archive_file" "lambda_package" {
  count =  var.filename == null ? 1 : 0
  type        = "zip"
  source_file = "${path.module}/samples/${var.example}"
  output_path = "function-${var.example}.zip"
}

resource "aws_security_group" "lambda" {
  count       = length(var.subnets_id) > 0 ? 1 : 0
  name        = "Lambda ${var.function_name}"
  vpc_id      = var.vpc_id
  description = var.description
  tags = {
    Name        = var.function_name
    Environment = var.environment_name
  }
}

resource "aws_security_group_rule" "example" {
  count       = length(var.subnets_id) > 0 && var.enable_outgoing_traffic == true ? 1 : 0
 
  type              = "egress"
  from_port         = 0
  to_port           = 65535
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.lambda[0].id
}


resource "aws_lambda_layer_version" "layers" {
  for_each = { for layer in var.layers : layer.layer_name => layer }
  filename    = "${path.module}/custom_lambdas/${each.value.file_name}"
  layer_name  = each.value.layer_name
  description = each.value.description
  compatible_architectures = each.value.compatible_architectures

  compatible_runtimes = [var.runtime]
}

resource "aws_lambda_function" "lambda" {
  function_name     = var.function_name
  filename          = var.filename == null ? "function-${var.example}.zip" : "${path.module}/custom_lambdas/${var.filename}"
  source_code_hash  = var.filename == null ? data.archive_file.lambda_package[0].output_base64sha256 : filebase64sha256("${path.module}/custom_lambdas/${var.filename}")
  s3_bucket         = var.s3_bucket
  description       = var.description
  s3_key            = var.s3_key
  s3_object_version = var.s3_object_version
  handler           = var.handler
  layers            = try(aws_lambda_layer_version.layers[*].arn, null)
  publish           = var.publish
  role              = aws_iam_role.lambda.arn
  timeout           = var.timeout
  image_uri         = var.image_uri
  package_type      = var.package_type
  runtime           = var.runtime
  memory_size       = var.memory_size
  

  lifecycle {
    ignore_changes = [
    layers,
    handler,
    environment,
    timeout,
    source_code_hash
    ]
  }

  tracing_config {
      mode = var.tracing_config_mode
  }
  vpc_config {
    subnet_ids         = var.subnets_id
    security_group_ids = length(var.subnets_id) > 0 ? [aws_security_group.lambda[0].id] : []

  }
  dynamic "environment" {
    for_each = length(keys(var.environment)) == 0 ? [] : [true]
    content {
      variables = var.environment
    }
  }

  dynamic "file_system_config" {
    for_each = var.file_system_config
    content {
      arn              = file_system_config.value.efs_access_point
      local_mount_path = file_system_config.value.local_mount_path
    }
  }

  tags = {
    Name        = var.function_name
    Environment = var.environment_name
  }


}