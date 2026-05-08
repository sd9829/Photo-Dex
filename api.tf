module "http_api" {
  source = "./modules/http_api"
  name   = "photo-dex-api"

  cors_allow_origins = ["*"]
  cors_allow_methods = ["GET", "POST", "OPTIONS"]
  cors_allow_headers = ["authorization", "content-type"]
}

resource "aws_apigatewayv2_authorizer" "cognito_jwt" {
  api_id           = module.http_api.api_id
  name             = "photo-dex-cognito-jwt"
  authorizer_type  = "JWT"
  identity_sources = ["$request.header.Authorization"]

  jwt_configuration {
    audience = [aws_cognito_user_pool_client.photo_dex_web.id]
    issuer   = local.cognito_issuer_url
  }
}

output "api_invoke_url" {
  value = module.http_api.invoke_url
}

output "api_health_url" {
  value = "${module.http_api.invoke_url}/health"
}

output "api_vector_semantic_search_url" {
  value = "${module.http_api.invoke_url}/search"
}

output "api_admin_url" {
  value = "${module.http_api.invoke_url}/admin"
}

output "api_me_data_url" {
  value = "${module.http_api.invoke_url}/me/data"
}

output "api_captures_url" {
  value = "${module.http_api.invoke_url}/captures"
}

output "api_capture_decision_url_template" {
  value = "${module.http_api.invoke_url}/captures/{captureId}/decision"
}

output "api_upload_init_url" {
  value = "${module.http_api.invoke_url}/uploads/init"
}
