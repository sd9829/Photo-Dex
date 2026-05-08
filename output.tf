# outputs generated site bucket name.
output "site_bucket_name" {
  value = aws_s3_bucket.site.bucket
}

# outputs cloudfront public url
# use to connect to the frontend site!
output "cloudfront_url" {
  value = "https://${aws_cloudfront_distribution.site.domain_name}"
}

# Expose the URL users should prefer; this flips to the custom domain when Route 53 is active.
output "frontend_url" {
  value = local.frontend_site_url
}

# for invalidation (not important yet)
output "cloudfront_distribution_id" {
  value = aws_cloudfront_distribution.site.id
}


# outputs the API Gateway route ID
output "http_api_id" {
  value = module.http_api.api_id
}

output "uploads_bucket_name" {
  value = aws_s3_bucket.uploads.bucket
}

output "uploads_bucket_arn" {
  value = aws_s3_bucket.uploads.arn
}

output "capture_processing_lambda_name" {
  value = module.capture_processing_lambda.function_name
}

output "capture_processing_lambda_arn" {
  value = module.capture_processing_lambda.arn
}

output "capture_processing_failure_alarm_name" {
  value = aws_cloudwatch_metric_alarm.capture_processing_failures.alarm_name
}

output "capture_processing_alerts_topic_arn" {
  value = aws_sns_topic.capture_processing_alerts.arn
}

output "photo_dex_data_table_name" {
  value = aws_dynamodb_table.photo_dex_data.name
}

output "photo_dex_data_table_arn" {
  value = aws_dynamodb_table.photo_dex_data.arn
}

output "ecs_runner_cluster_name" {
  value = module.ecs_runner_stack.cluster_name
}

output "ecs_runner_task_definition_arn" {
  value = module.ecs_runner_stack.task_definition_arn
}

output "ecs_runner_subnet_id" {
  value = module.ecs_runner_stack.subnet_id
}

output "ecs_runner_security_group_id" {
  value = module.ecs_runner_stack.security_group_id
}

output "ecs_runner_log_group" {
  value = module.ecs_runner_stack.log_group_name
}

output "ecs_runner_ecr_repository_url" {
  value = module.ecs_runner_stack.ecr_repository_url
}

output "cognito_user_pool_id" {
  value = aws_cognito_user_pool.photo_dex.id
}

output "cognito_user_pool_arn" {
  value = aws_cognito_user_pool.photo_dex.arn
}

output "cognito_user_pool_client_id" {
  value = aws_cognito_user_pool_client.photo_dex_web.id
}

output "cognito_hosted_ui_domain" {
  value = aws_cognito_user_pool_domain.photo_dex.domain
}

output "cognito_hosted_ui_domain_url" {
  value = local.cognito_domain_url
}

output "cognito_user_pool_issuer_url" {
  value = local.cognito_issuer_url
}

output "cognito_callback_urls" {
  value = local.cognito_callback_urls
}

output "cognito_logout_urls" {
  value = local.cognito_logout_urls
}

output "route53_frontend_record_name" {
  value = local.custom_frontend_enabled ? aws_route53_record.frontend_alias[0].name : ""
}

# outputs the www domain.
output "route53_frontend_www_record_name" {
  value = local.custom_frontend_enabled ? aws_route53_record.frontend_www_alias[0].name : ""
}

# outputs the domain's hosted zone.
output "route53_hosted_zone_name" {
  value = local.custom_frontend_enabled ? data.aws_route53_zone.frontend[0].name : ""
}

output "cognito_group_names" {
  value = [
    aws_cognito_user_group.player.name,
    aws_cognito_user_group.admin.name,
  ]
}
