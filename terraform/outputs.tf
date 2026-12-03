output "user_pool_id" {
  description = "Cognito user pool ID."
  value       = aws_cognito_user_pool.this.id
}

output "client_id" {
  description = "Public SPA app client ID. It is not a secret."
  value       = aws_cognito_user_pool_client.web.id
}

output "issuer" {
  description = "OIDC issuer used by the FastAPI JWT verifier."
  value       = "https://cognito-idp.${var.region}.amazonaws.com/${aws_cognito_user_pool.this.id}"
}

output "cognito_domain" {
  description = "Hosted login domain used by the React app."
  value       = "https://${aws_cognito_user_pool_domain.this.domain}.auth.${var.region}.amazoncognito.com"
}
output "decks_table_name" {
  value = aws_dynamodb_table.decks.name
}

output "backend_repository_url" {
  description = "ECR repository URL for the FastAPI backend."
  value       = aws_ecr_repository.backend.repository_url
}

output "llm_repository_url" {
  description = "ECR repository URL for the private LLM."
  value       = aws_ecr_repository.llm.repository_url
}

output "alb_dns_name" {
  description = "StudyBuddy application load balancer DNS name"
  value       = aws_lb.studybuddy.dns_name
}

output "frontend_bucket_name" {
  description = "S3 bucket hosting the StudyBuddy frontend"
  value       = aws_s3_bucket.frontend.bucket
}

output "cloudfront_url" {
  description = "StudyBuddy public HTTPS URL"
  value       = "https://${aws_cloudfront_distribution.studybuddy.domain_name}"
}

output "cloudfront_distribution_id" {
  description = "StudyBuddy CloudFront distribution ID"
  value       = aws_cloudfront_distribution.studybuddy.id
}

output "github_actions_role_arn" {
  description = "IAM role assumed by GitHub Actions through OIDC"
  value       = aws_iam_role.github_actions.arn
}

output "alerts_topic_arn" {
  description = "SNS topic for StudyBuddy monitoring alerts"
  value       = aws_sns_topic.alerts.arn
}