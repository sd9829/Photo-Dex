# AWS region pulled from github repo variable
variable "aws_region" {
  type        = string
  description = "AWS region to deploy resources in"
}

variable "ecs_vpc_cidr" {
  type        = string
  description = "CIDR block for the minimal ECS runner VPC"
  default     = "10.60.0.0/16"
}

variable "ecs_public_subnet_cidr" {
  type        = string
  description = "CIDR block for the ECS runner public subnet"
  default     = "10.60.1.0/24"
}

variable "ecs_cluster_name" {
  type        = string
  description = "ECS cluster name for python task runner"
  default     = "photo-dex-data-gen-cluster"
}

variable "ecs_task_family" {
  type        = string
  description = "Task definition family for python runner"
  default     = "photo-dex-data-gen"
}

variable "ecs_task_cpu" {
  type        = string
  description = "Task CPU units"
  default     = "256"
}

variable "ecs_task_memory" {
  type        = string
  description = "Task memory in MiB"
  default     = "512"
}

variable "backup_s3_bucket" {
  type        = string
  description = "S3 bucket used save any backups generated locally or by the ECS runner tasks. Must be in the same region as other resources."
  default     = ""
}

variable "ecs_backup_s3_bucket" {
  type        = string
  description = "Override S3 bucket for ECS image backup/restore. Defaults to backup_s3_bucket when empty."
  default     = ""
}

variable "ecs_backup_enabled" {
  type        = bool
  description = "Enable automatic image backup/restore hooks for ECS image lifecycle."
  default     = true
}

variable "ecs_backup_s3_prefix" {
  type        = string
  description = "S3 key prefix used for ECS image backup archives."
  default     = "ecs-backups/go-runner"
}

variable "ecs_trigger_on_apply" {
  type        = bool
  description = "Run one ECS task automatically after terraform apply."
  default     = false
}

variable "ecs_trigger_on_new_image" {
  type        = bool
  description = "When true, run one ECS task immediately after a new image is built and pushed to ECR (does not trigger on backup restores)."
  default     = true
}

variable "local_auth_callback_urls" {
  type        = list(string)
  description = "Local development callback URLs allowed for Cognito sign-in."
  default = [
    "http://localhost:3000/",
    "http://localhost:5173/",
  ]
}

variable "local_auth_logout_urls" {
  type        = list(string)
  description = "Local development logout URLs allowed for Cognito sign-out."
  default = [
    "http://localhost:3000/",
    "http://localhost:5173/",
  ]
}

variable "additional_auth_callback_urls" {
  type        = list(string)
  description = "Additional deployed callback URLs to register with Cognito, such as a custom frontend domain."
  default     = []
}

variable "additional_auth_logout_urls" {
  type        = list(string)
  description = "Additional deployed logout URLs to register with Cognito, such as a custom frontend domain."
  default     = []
}

variable "cognito_domain_prefix" {
  type        = string
  description = "Optional override for the Cognito hosted UI domain prefix. Must be unique within the AWS region and use lowercase letters, numbers, or hyphens."
  default     = ""
}

variable "frontend_custom_domain" {
  type        = string
  description = "Optional custom frontend hostname, such as app.example.com. Leave empty to keep the default CloudFront domain."
  # the "apex" (main) domain of of the app. hooks up to cloudfront.
  default = ""
}

variable "route53_zone_name" {
  type        = string
  description = "Existing Route 53 hosted zone name for the custom frontend domain, such as example.com. Leave empty to disable Route 53 custom-domain resources."
  # the hosted zone used by apex and www domain.
  default = ""
}

variable "enable_frontend_custom_domain" {
  type        = bool
  description = "Enable the Route 53/ACM custom frontend domain path. Set false for isolated dev deployments that should stay on the default CloudFront hostname."
  default     = false
}

variable "capture_processing_bedrock_vision_model_id" {
  type        = string
  description = "Bedrock model ID used to inspect the uploaded image directly before Pokemon association."
  default     = "us.amazon.nova-2-lite-v1:0"
}

variable "capture_processing_bedrock_pokemon_reference_source" {
  type        = string
  description = "Allowed Gen 1 Pokemon reference source for the Bedrock association prompt. Supports resource: and file: prefixes."
  default     = "resource:reference/gen1-bedrock-pokemon-reference.json"
}

variable "vector_semantic_embedding_model_id" {
  type        = string
  description = "Bedrock embedding model used by the semantic helper Lambda."
  default     = "amazon.titan-embed-text-v2:0"
}

variable "vector_semantic_result_limit" {
  type        = number
  description = "Maximum number of semantic candidates returned to the capture-processing Lambda."
  default     = 5
}

variable "observability_alarm_email" {
  type        = string
  description = "Email address to subscribe to the Photo-Dex CloudWatch alarm SNS topic. Leave blank to skip the subscription during local or dry-run deployments."
}

variable "shared_dns_aws_access_key_id" {
  type        = string
  description = "Access key ID for the shared DNS AWS account that owns the Route 53 hosted zone."
  default     = ""
  sensitive   = true
}

variable "shared_dns_aws_secret_access_key" {
  type        = string
  description = "Secret access key for the shared DNS AWS account that owns the Route 53 hosted zone."
  default     = ""
  sensitive   = true
}

