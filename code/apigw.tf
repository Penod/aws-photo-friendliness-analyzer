resource "aws_api_gateway_rest_api" "photo_friendliness_api" {
  name        = "photo-friendliness-api"
  description = "API for the Photo Friendliness Analyzer project"

  endpoint_configuration {
    types = ["REGIONAL"]
  }
}

resource "aws_api_gateway_resource" "friendly" {
  rest_api_id = aws_api_gateway_rest_api.photo_friendliness_api.id
  parent_id   = aws_api_gateway_rest_api.photo_friendliness_api.root_resource_id
  path_part   = "friendly"
}

resource "aws_api_gateway_method" "post_friendly" {
  rest_api_id   = aws_api_gateway_rest_api.photo_friendliness_api.id
  resource_id   = aws_api_gateway_resource.friendly.id
  http_method   = "POST"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "lambda_proxy" {
  rest_api_id             = aws_api_gateway_rest_api.photo_friendliness_api.id
  resource_id             = aws_api_gateway_resource.friendly.id
  http_method             = aws_api_gateway_method.post_friendly.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.photo_friendliness_analyzer.invoke_arn
}

resource "aws_api_gateway_deployment" "dev" {
  depends_on = [
    aws_api_gateway_integration.lambda_proxy
  ]

  rest_api_id = aws_api_gateway_rest_api.photo_friendliness_api.id
  stage_name  = "dev"
}

resource "aws_lambda_permission" "allow_api_gateway" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.photo_friendliness_analyzer.function_name
  principal     = "apigateway.amazonaws.com"

  source_arn = "${aws_api_gateway_rest_api.photo_friendliness_api.execution_arn}/*/*/*"
}

output "deployment_invoke_url" {
  description = "Deployment invoke URL"
  value       = aws_api_gateway_deployment.dev.invoke_url
}

output "api_endpoint" {
  description = "Photo Friendliness Analyzer endpoint"
  value       = "${aws_api_gateway_deployment.dev.invoke_url}/${aws_api_gateway_resource.friendly.path_part}"
}
