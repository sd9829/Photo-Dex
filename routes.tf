module "health_route" {
  source = "./modules/http_api_lambda_route"

  api_id            = module.http_api.api_id
  api_execution_arn = module.http_api.execution_arn

  route_key = "GET /health"

  lambda_invoke_arn    = module.scrambler_lambda.invoke_arn
  lambda_function_name = module.scrambler_lambda.function_name
}

module "vector_semantic_search_route" {
  source = "./modules/http_api_lambda_route"

  api_id            = module.http_api.api_id
  api_execution_arn = module.http_api.execution_arn

  route_key = "GET /search"

  lambda_invoke_arn    = module.vector_semantic_search_lambda.invoke_arn
  lambda_function_name = module.vector_semantic_search_lambda.function_name
}

module "admin_route" {
  source = "./modules/http_api_lambda_route"

  api_id            = module.http_api.api_id
  api_execution_arn = module.http_api.execution_arn

  route_key = "GET /admin"

  lambda_invoke_arn    = module.scrambler_lambda.invoke_arn
  lambda_function_name = module.scrambler_lambda.function_name

  authorization_type = "JWT"
  authorizer_id      = aws_apigatewayv2_authorizer.cognito_jwt.id
}

module "me_data_route" {
  source = "./modules/http_api_lambda_route"

  api_id            = module.http_api.api_id
  api_execution_arn = module.http_api.execution_arn

  route_key = "GET /me/data"

  lambda_invoke_arn    = module.scrambler_lambda.invoke_arn
  lambda_function_name = module.scrambler_lambda.function_name

  authorization_type = "JWT"
  authorizer_id      = aws_apigatewayv2_authorizer.cognito_jwt.id
}

module "captures_route" {
  source = "./modules/http_api_lambda_route"

  api_id            = module.http_api.api_id
  api_execution_arn = module.http_api.execution_arn

  route_key = "POST /captures"

  lambda_invoke_arn    = module.scrambler_lambda.invoke_arn
  lambda_function_name = module.scrambler_lambda.function_name

  authorization_type = "JWT"
  authorizer_id      = aws_apigatewayv2_authorizer.cognito_jwt.id
}

module "capture_decision_route" {
  source = "./modules/http_api_lambda_route"

  api_id            = module.http_api.api_id
  api_execution_arn = module.http_api.execution_arn

  route_key = "POST /captures/{captureId}/decision"

  lambda_invoke_arn    = module.scrambler_lambda.invoke_arn
  lambda_function_name = module.scrambler_lambda.function_name

  authorization_type = "JWT"
  authorizer_id      = aws_apigatewayv2_authorizer.cognito_jwt.id
}

module "upload_init_route" {
  source = "./modules/http_api_lambda_route"

  api_id            = module.http_api.api_id
  api_execution_arn = module.http_api.execution_arn

  route_key = "POST /uploads/init"

  lambda_invoke_arn    = module.scrambler_lambda.invoke_arn
  lambda_function_name = module.scrambler_lambda.function_name

  authorization_type = "JWT"
  authorizer_id      = aws_apigatewayv2_authorizer.cognito_jwt.id
}
