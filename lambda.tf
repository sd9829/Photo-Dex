data "external" "scrambler_build" {
  program = ["bash", "${path.root}/lambda/scrambler/build_scrambler_jar.sh"]

  query = {
    source_hash = sha256(join("", [
      for f in fileset("${path.root}/lambda/scrambler/src", "**") :
      filesha256("${path.root}/lambda/scrambler/src/${f}")
    ]))
    pom_hash = filesha256("${path.root}/lambda/scrambler/pom.xml")
  }
}

locals {
  scrambler_jar_path = data.external.scrambler_build.result.jar_path
}

module "scrambler_lambda" { # Module block to call the lambda function module with specific parameters for the scrambler lambda function
  source = "./modules/lambda_function"

  function_name            = "photo-dex-scrambler"
  filename                 = local.scrambler_jar_path
  runtime                  = "java17"
  handler                  = "com.photodex.lambda.api.ScrambleHandler::handleRequest" # Handler for lambda function package.class::method
  create_additional_policy = true
  additional_policy_json   = data.aws_iam_policy_document.scrambler_dynamodb_access.json

  environment = {
    PHOTO_DEX_DATA_TABLE_NAME     = aws_dynamodb_table.photo_dex_data.name
    PHOTO_DEX_UPLOADS_BUCKET_NAME = aws_s3_bucket.uploads.bucket
  }
}

module "post_confirmation_lambda" {
  source = "./modules/lambda_function"

  function_name            = "photo-dex-post-confirmation"
  filename                 = local.scrambler_jar_path
  runtime                  = "java17"
  handler                  = "com.photodex.lambda.api.PlayerGroupAssignmentHandler::handleRequest"
  timeout                  = 5
  create_additional_policy = true
  additional_policy_json   = data.aws_iam_policy_document.post_confirmation_group_assignment.json
}

module "capture_processing_lambda" {
  source = "./modules/lambda_function"

  function_name            = "photo-dex-capture-processing"
  filename                 = local.scrambler_jar_path
  runtime                  = "java17"
  handler                  = "com.photodex.lambda.capture.UploadProcessingHandler::handleRequest"
  timeout                  = 60
  create_additional_policy = true
  additional_policy_json   = data.aws_iam_policy_document.capture_processing_dynamodb_access.json
  managed_policy_arns      = ["arn:aws:iam::aws:policy/AmazonBedrockFullAccess"]

  environment = {
    PHOTO_DEX_DATA_TABLE_NAME              = aws_dynamodb_table.photo_dex_data.name
    PHOTO_DEX_BEDROCK_VISION_MODEL_ID      = var.capture_processing_bedrock_vision_model_id
    PHOTO_DEX_VECTOR_SEMANTIC_API_URL      = "${module.http_api.invoke_url}/search"
    PHOTO_DEX_VECTOR_SEMANTIC_RESULT_LIMIT = tostring(var.vector_semantic_result_limit)
  }
}
