# resource "aws_api_gateway_rest_api" "pix_api" {
#   name = "pix-callback-api"
# }

# resource "aws_api_gateway_resource" "proxy" {
#   rest_api_id = aws_api_gateway_rest_api.pix_api.id
#   parent_id   = aws_api_gateway_rest_api.pix_api.root_resource_id
#   path_part   = "{proxy+}"
# }

# resource "aws_api_gateway_method" "proxy" {
#   rest_api_id   = aws_api_gateway_rest_api.pix_api.id
#   resource_id   = aws_api_gateway_resource.proxy.id
#   http_method   = "POST"
#   authorization = "NONE"
# }

# resource "aws_api_gateway_integration" "proxy" {
#   rest_api_id = aws_api_gateway_rest_api.pix_api.id
#   resource_id = aws_api_gateway_resource.proxy.id
#   http_method = "POST"

#   type = "AWS_PROXY"
  
#   uri = "arn:aws:apigateway:us-east-1:events:action/PutEvents"
# }

# # resource "aws_api_gateway_integration_response" "proxy" {
# #   rest_api_id = aws_api_gateway_rest_api.pix_api.id
# #   resource_id = aws_api_gateway_resource.proxy.id
# #   http_method = aws_api_gateway_method.proxy.http_method
# #   status_code = "200"

# #   response_templates = {
# #     "application/json" = "{\"message\": \"Success\"}"
# #   }
# # }

# resource "aws_api_gateway_method_response" "proxy" {
#   rest_api_id = aws_api_gateway_rest_api.pix_api.id
#   resource_id = aws_api_gateway_resource.proxy.id
#   http_method = aws_api_gateway_method.proxy.http_method
#   status_code = "200"

#   response_models = {
#     "application/json" = "Empty"
#   }
# }