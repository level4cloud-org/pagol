resource "aws_iam_role_policy" "openapi" {
    count = local.workspace.enable_openapi_deploy ? 1 : 0

    name = "OpenAPIDeployRole-policy"
    
    role = aws_iam_role.openapi[0].id

    policy = jsonencode({
        Version = "2012-10-17"
        Statement = [
        {
            Sid = ""
            Action = local.workspace.account_name != "shared-services" ? ["iam:PassRole"] : ["iam:PassRole", "sts:AssumeRole"]
            Effect   = "Allow"
            Resource = local.workspace.account_name != "shared-services" ? ["arn:aws:iam::${local.workspace.aws_account_id}:role/service-role/event-bridge-to-hub-bus", "arn:aws:iam::${local.workspace.aws_account_id}:role/apigateway-invoke-lambda-role", "arn:aws:iam::${local.workspace.aws_account_id}:role/apigateway-send-sqs-role"] : ["*"]
        },
        {
            Sid = "APIActions"
            Action = [
                "apigateway:DELETE",
                "apigateway:PUT",
                "apigateway:POST",
                "apigateway:GET",
                "apigateway:PATCH",
                "apigateway:UpdateRestApiPolicy",
                "apigateway:UpdateRestApiPolicy",
                "tag:TagResources",
                "tag:UntagResources",
                "apigateway:SetWebACL",
                "wafv2:AssociateWebACL",
                "iam:CreateServiceLinkedRole"
            ]
            Effect   = "Allow"
            Resource = "*"
        },
        {
            Sid = "CloudWatchActions"
            Action = [
                "logs:CreateLogGroup",
                "logs:DeleteLogGroup",
                "logs:CreateLogDelivery",
                "logs:PutResourcePolicy",
                "logs:UpdateLogDelivery",
                "logs:DeleteLogDelivery",
                "logs:DescribeResourcePolicies",
                "logs:GetLogDelivery",
                "logs:ListLogDeliveries"
            ]
            Effect   = "Allow"
            Resource = "*"
        },
        {
            Sid = "LogActions"
            Action = [
                "logs:DescribeLogGroups",
                "logs:DescribeLogStreams",
                "logs:GetLogEvents",
                "logs:FilterLogEvents"
            ]
            Effect   = "Allow"
            Resource = ["arn:aws:logs:*:${local.workspace.aws_account_id}:log-group:*"]
        },
        {
            Sid = "CustomDomainActions"
            Action = [
                "acm:ListCertificates",
                "route53:ChangeResourceRecordSets",
                "route53:ListHostedZones",
                "route53:ListHostedZonesByName",
                "route53:ListResourceRecordSets"
            ]
            Effect   = "Allow"
            Resource = "*"
        }
        ]
    })
}

resource "aws_iam_role" "openapi" {
    count = local.workspace.enable_openapi_deploy ? 1 : 0

    name = "OpenAPIDeploy"

    assume_role_policy = jsonencode({
        Version = "2012-10-17"
        Statement = [
        {
            Action = "sts:AssumeRole"
            Effect = "Allow"
            Sid    = ""
            Principal = {
            AWS = local.workspace.account_name != "shared-services" ? [
                    "arn:aws:iam::${local.workspace.aws_account_id}:root",
                    "arn:aws:sts::${local.workspace.shared_account_id}:assumed-role/OpenAPIDeploy/lambda_session",
                    "arn:aws:iam::${local.workspace.shared_account_id}:role/OpenAPIDeploy"] : [
                    "arn:aws:iam::${local.workspace.aws_account_id}:root",
                    "arn:aws:iam::101439088956:root"
                ]
            }
        },
        ]
    })
}