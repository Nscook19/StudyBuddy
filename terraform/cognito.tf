resource "aws_cognito_user_pool" "this" {
  name                     = "studybuddy-${var.environment}"
  username_attributes      = ["email"]
  auto_verified_attributes = ["email"]
  deletion_protection      = "INACTIVE"

  admin_create_user_config {
    allow_admin_create_user_only = false
  }

  password_policy {
    minimum_length                   = 8
    require_lowercase                = true
    require_numbers                  = true
    require_uppercase                = false
    require_symbols                  = false
    temporary_password_validity_days = 7
  }

  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }
}

resource "aws_cognito_user_pool_domain" "this" {
  domain                = var.domain_prefix
  user_pool_id          = aws_cognito_user_pool.this.id
  managed_login_version = 1
}

resource "aws_cognito_user_pool_client" "web" {
  name         = "studybuddy-${var.environment}-web"
  user_pool_id = aws_cognito_user_pool.this.id

  # Amplify uses S256 PKCE with this public authorization-code client.
  generate_secret                      = false
  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_flows                  = ["code"]
  allowed_oauth_scopes                 = ["openid", "email", "profile"]
  supported_identity_providers         = ["COGNITO"]

  callback_urls = distinct(concat(var.callback_urls, [
    "https://${aws_cloudfront_distribution.studybuddy.domain_name}/"
  ]))

  logout_urls = distinct(concat(var.logout_urls, [
    "https://${aws_cloudfront_distribution.studybuddy.domain_name}/"
  ]))

  prevent_user_existence_errors = "ENABLED"
}
