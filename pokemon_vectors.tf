module "pokemon_vectors" {
  source = "./modules/pokemon_vectors"

  aws_region               = var.aws_region
  pokemon_data_bucket_name = module.ecs_runner_stack.pokemon_data_bucket_name
}

output "pokemon_vectors_bucket_name" {
  value = module.pokemon_vectors.vector_bucket_name
}

output "pokemon_vectors_index_name" {
  value = module.pokemon_vectors.index_name
}

output "pokemon_vectorizer_lambda_name" {
  value = module.pokemon_vectors.lambda_function_name
}
