locals {
  cloudfront_site_url = "https://${aws_cloudfront_distribution.site.domain_name}"
  frontend_custom_domain_hostname = trimsuffix(
    trimprefix(
      trimprefix(var.frontend_custom_domain, "https://"),
      "http://"
    ),
    "/"
  )
  route53_zone_name_normalized = trimsuffix(var.route53_zone_name, ".")

  # Custom frontend is enabled only when the domain toggle is on and both the hostname and hosted zone are provided.
  custom_frontend_enabled = var.enable_frontend_custom_domain && local.frontend_custom_domain_hostname != "" && local.route53_zone_name_normalized != ""

  # sets apex domain using config when frontend is enabled.
  frontend_site_url = local.custom_frontend_enabled ? "https://${local.frontend_custom_domain_hostname}" : local.cloudfront_site_url

  # creates a www domain from the apex domain.
  frontend_www_domain_hostname = local.custom_frontend_enabled ? "www.${local.frontend_custom_domain_hostname}" : ""

  # deploys apex and www domain when enabled, otherwise uses just frontend.
  deployed_auth_urls = local.custom_frontend_enabled ? ["${local.frontend_site_url}/", "${local.frontend_site_url}/capture", "https://${local.frontend_www_domain_hostname}/", "https://${local.frontend_www_domain_hostname}/capture", ] : ["${local.frontend_site_url}/", "${local.frontend_site_url}/capture", ]

  cognito_callback_urls = distinct(concat(
    var.local_auth_callback_urls,
    local.deployed_auth_urls,
    var.additional_auth_callback_urls
  ))

  cognito_logout_urls = distinct(concat(
    var.local_auth_logout_urls,
    local.deployed_auth_urls,
    var.additional_auth_logout_urls
  ))

  cognito_domain_prefix = var.cognito_domain_prefix != "" ? var.cognito_domain_prefix : "photo-dex-${random_id.suffix.hex}"
  cognito_domain_url    = "https://${aws_cognito_user_pool_domain.photo_dex.domain}.auth.${var.aws_region}.amazoncognito.com"
  cognito_issuer_url    = "https://cognito-idp.${var.aws_region}.amazonaws.com/${aws_cognito_user_pool.photo_dex.id}"
}

data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "post_confirmation_group_assignment" {
  statement {
    effect = "Allow"
    actions = [
      "cognito-idp:AdminAddUserToGroup",
    ]
    resources = [aws_cognito_user_pool.photo_dex.arn]
  }
}

resource "aws_cognito_user_pool" "photo_dex" {
  name = "photo-dex-users"

  auto_verified_attributes = ["email"]
  username_attributes      = ["email"]

  deletion_protection = "INACTIVE"
  mfa_configuration   = "OFF"

  admin_create_user_config {
    allow_admin_create_user_only = false
  }

  password_policy {
    minimum_length                   = 8
    require_lowercase                = true
    require_numbers                  = true
    require_symbols                  = false
    require_uppercase                = true
    temporary_password_validity_days = 7
  }

  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }

  lambda_config {
    post_confirmation = module.post_confirmation_lambda.arn
  }
}

resource "aws_cognito_user_pool_client" "photo_dex_web" {
  name         = "photo-dex-web"
  user_pool_id = aws_cognito_user_pool.photo_dex.id

  generate_secret                      = false
  prevent_user_existence_errors        = "ENABLED"
  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_flows                  = ["code"]
  allowed_oauth_scopes                 = ["email", "openid", "profile"]
  supported_identity_providers         = ["COGNITO"]

  callback_urls = local.cognito_callback_urls
  logout_urls   = local.cognito_logout_urls

  explicit_auth_flows = [
    "ALLOW_REFRESH_TOKEN_AUTH",
    "ALLOW_USER_SRP_AUTH",
    "ALLOW_USER_PASSWORD_AUTH",
  ]

  access_token_validity  = 1
  id_token_validity      = 1
  refresh_token_validity = 30

  token_validity_units {
    access_token  = "hours"
    id_token      = "hours"
    refresh_token = "days"
  }
}

resource "aws_cognito_user_pool_domain" "photo_dex" {
  domain       = local.cognito_domain_prefix
  user_pool_id = aws_cognito_user_pool.photo_dex.id
}

resource "aws_cognito_user_group" "player" {
  user_pool_id = aws_cognito_user_pool.photo_dex.id
  name         = "player"
  description  = "Default authenticated Photo-Dex user"
  precedence   = 20
}

resource "aws_cognito_user_group" "admin" {
  user_pool_id = aws_cognito_user_pool.photo_dex.id
  name         = "admin"
  description  = "Photo-Dex administrator with elevated demo permissions"
  precedence   = 10
}

# Clears the Lambda trigger from the Cognito pool before the pool is removed from state
# during a preserve_cognito destroy. Without this, the Lambda functions cannot be fully
# destroyed because the pool still holds a reference to them in AWS.
resource "null_resource" "detach_cognito_lambda_on_destroy" {
  triggers = {
    pool_id    = aws_cognito_user_pool.photo_dex.id
    aws_region = var.aws_region
  }

  provisioner "local-exec" {
    when    = destroy
    command = "aws cognito-idp update-user-pool --user-pool-id '${self.triggers.pool_id}' --region '${self.triggers.aws_region}' --lambda-config '{}' 2>/dev/null || true"
  }

  depends_on = [module.post_confirmation_lambda]
}

resource "aws_lambda_permission" "allow_cognito_post_confirmation" {
  statement_id   = "AllowExecutionFromCognitoPostConfirmation"
  action         = "lambda:InvokeFunction"
  function_name  = module.post_confirmation_lambda.function_name
  principal      = "cognito-idp.amazonaws.com"
  source_account = data.aws_caller_identity.current.account_id
  source_arn     = aws_cognito_user_pool.photo_dex.arn
}
