module "keyword_injector" {
  source = "./modules/keyword_injector"

  aws_region = var.aws_region
}

module "ecs_runner_stack" {
  source = "./modules/ecs_runner_stack"

  aws_region               = var.aws_region
  ecs_vpc_cidr             = var.ecs_vpc_cidr
  ecs_public_subnet_cidr   = var.ecs_public_subnet_cidr
  ecs_cluster_name         = var.ecs_cluster_name
  ecs_task_family          = var.ecs_task_family
  ecs_task_cpu             = var.ecs_task_cpu
  ecs_task_memory          = var.ecs_task_memory
  backup_s3_bucket         = var.backup_s3_bucket
  ecs_backup_s3_bucket     = var.ecs_backup_s3_bucket
  ecs_backup_enabled       = var.ecs_backup_enabled
  ecs_backup_s3_prefix     = var.ecs_backup_s3_prefix
  ecs_trigger_on_apply     = var.ecs_trigger_on_apply
  ecs_trigger_on_new_image = var.ecs_trigger_on_new_image
  docker_context_dir       = "${path.module}/ecs_runner/data_gen"
  bedrock_runtime_endpoint = module.keyword_injector.bedrock_runtime_endpoint
  bedrock_invoke_policy    = module.keyword_injector.invoke_policy_json
}

moved {
  from = aws_vpc.ecs_runner
  to   = module.ecs_runner_stack.aws_vpc.ecs_runner
}

moved {
  from = aws_subnet.ecs_runner_public
  to   = module.ecs_runner_stack.aws_subnet.ecs_runner_public
}

moved {
  from = aws_internet_gateway.ecs_runner
  to   = module.ecs_runner_stack.aws_internet_gateway.ecs_runner
}

moved {
  from = aws_route_table.ecs_runner_public
  to   = module.ecs_runner_stack.aws_route_table.ecs_runner_public
}

moved {
  from = aws_route_table_association.ecs_runner_public
  to   = module.ecs_runner_stack.aws_route_table_association.ecs_runner_public
}

moved {
  from = aws_security_group.ecs_runner_task
  to   = module.ecs_runner_stack.aws_security_group.ecs_runner_task
}

moved {
  from = aws_ecr_repository.go_runner
  to   = module.ecs_runner_stack.aws_ecr_repository.go_runner
}

moved {
  from = aws_ecs_cluster.go_runner
  to   = module.ecs_runner_stack.aws_ecs_cluster.go_runner
}

moved {
  from = aws_cloudwatch_log_group.go_runner
  to   = module.ecs_runner_stack.aws_cloudwatch_log_group.go_runner
}

moved {
  from = aws_iam_role.ecs_task_execution_role
  to   = module.ecs_runner_stack.aws_iam_role.ecs_task_execution_role
}

moved {
  from = aws_iam_role_policy_attachment.ecs_task_execution_policy
  to   = module.ecs_runner_stack.aws_iam_role_policy_attachment.ecs_task_execution_policy
}

moved {
  from = aws_iam_role.ecs_task_role
  to   = module.ecs_runner_stack.aws_iam_role.ecs_task_role
}

moved {
  from = null_resource.build_and_push
  to   = module.ecs_runner_stack.null_resource.build_and_push
}

moved {
  from = aws_ecs_task_definition.go_runner
  to   = module.ecs_runner_stack.aws_ecs_task_definition.go_runner
}
