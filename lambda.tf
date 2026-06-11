data "archive_file" "lambda" {
  type        = "zip"
  source_file = "${path.module}/src/index.py"
  output_path = "${path.module}/src/function.zip"
}

resource "aws_lambda_function" "this" {
  filename      = data.archive_file.lambda.output_path
  function_name = local.name_prefix
  role          = aws_iam_role.lambda_exec.arn
  handler       = "index.handler"
  runtime       = "python3.13"
  timeout       = var.lambda_timeout
  memory_size   = var.lambda_memory_size
  code_sha256   = data.archive_file.lambda.output_base64sha256
  layers        = [aws_lambda_layer_version.dependencies.arn]

  environment {
    variables = {
      ENVIRONMENT    = var.environment
      LOG_LEVEL      = var.app_log_level
      DB_HOST        = var.db_host
      DB_PORT        = var.db_port
      DB_NAME        = var.db_name
      API_ENDPOINT   = var.api_endpoint
      API_TIMEOUT_MS = var.api_timeout_ms
      ORACLE_DB_SECRET_ARN   = var.oracle_db_secret_arn
      POSTGRES_DB_SECRET_ARN = var.postgres_db_secret_arn
    }
  }

  vpc_config {
    subnet_ids         = var.subnet_ids
    security_group_ids = [aws_security_group.lambda.id]
  }

  logging_config {
    log_format            = "JSON"
    application_log_level = var.app_log_level
    system_log_level      = "WARN"
    log_group             = aws_cloudwatch_log_group.lambda.name
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_vpc_execution,
    aws_iam_role_policy_attachment.lambda_read_secrets,
    aws_cloudwatch_log_group.lambda,
  ]
}
