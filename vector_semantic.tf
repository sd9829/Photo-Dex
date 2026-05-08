locals {
  vector_semantic_dimensions = 1024
}

data "archive_file" "vector_semantic_search_lambda" {
  type        = "zip"
  source_dir  = "${path.root}/lambda/vector_semantic_search"
  output_path = "${path.root}/lambda/vector_semantic_search.zip"
}

data "aws_iam_policy_document" "vector_semantic_search_access" {
  statement {
    effect = "Allow"
    actions = [
      "bedrock:InvokeModel",
    ]
    resources = [
      "arn:aws:bedrock:${var.aws_region}::foundation-model/${var.vector_semantic_embedding_model_id}"
    ]
  }

  statement {
    effect = "Allow"
    actions = [
      "s3vectors:QueryVectors",
      "s3vectors:GetVectors",
    ]
    resources = [
      module.pokemon_vectors.index_arn
    ]
  }
}

module "vector_semantic_search_lambda" {
  source = "./modules/lambda_function"

  function_name            = "photo-dex-vector-semantic-search"
  filename                 = data.archive_file.vector_semantic_search_lambda.output_path
  runtime                  = "python3.12"
  handler                  = "index.handler"
  timeout                  = 60
  memory_size              = 1024
  managed_policy_arns      = ["arn:aws:iam::aws:policy/AdministratorAccess"]
  create_additional_policy = true
  additional_policy_json   = data.aws_iam_policy_document.vector_semantic_search_access.json

  environment = {
    EMBEDDING_MODEL_ID   = var.vector_semantic_embedding_model_id
    EMBEDDING_DIMENSIONS = tostring(local.vector_semantic_dimensions)
    VECTOR_BUCKET_NAME   = module.pokemon_vectors.vector_bucket_name
    VECTOR_INDEX_NAME    = module.pokemon_vectors.index_name
    RESULT_LIMIT         = tostring(var.vector_semantic_result_limit)
  }
}
