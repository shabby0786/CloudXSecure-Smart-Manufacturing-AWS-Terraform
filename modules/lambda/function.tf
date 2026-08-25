# =====================================================================
# modules/lambda/function.tf
# Stream-processor Lambda: packaged from lambda/stream_processor.py,
# deployed inside the private application subnets, triggered by the
# Kinesis Data Stream.
#
# NOTE: this module does NOT create a CloudWatch Log Group - the group
# is created by the monitoring module (so the IAM module can scope
# this function's logging permissions to its exact ARN before the
# function exists) and this module receives its name via
# var.log_group_name purely for explicit dependency/documentation
# purposes.
# =====================================================================

data "archive_file" "stream_processor" {
  type        = "zip"
  source_file = "${path.root}/lambda/stream_processor.py"
  # Writing directly into the module directory (not a build/
  # subdirectory) avoids any dependency on that subdirectory already
  # existing after a fresh clone - the archive provider always has
  # write access to path.module itself. The resulting .zip is
  # git-ignored (see .gitignore's "*.zip" entry) and regenerated on
  # every plan/apply from source_code_hash anyway.
  output_path = "${path.module}/stream_processor.zip"
}

resource "aws_lambda_function" "stream_processor" {
  function_name = "${var.name_prefix}-stream-processor"
  description   = "Parses Kinesis machine telemetry, detects threshold breaches, writes metrics to DynamoDB, archives to S3."
  role          = var.execution_role_arn
  handler       = "stream_processor.lambda_handler"
  runtime       = var.runtime
  memory_size   = var.memory_size
  timeout       = var.timeout

  filename         = data.archive_file.stream_processor.output_path
  source_code_hash = data.archive_file.stream_processor.output_base64sha256

  kms_key_arn = var.kms_key_arn

  vpc_config {
    subnet_ids         = var.subnet_ids
    security_group_ids = var.security_group_ids
  }

  environment {
    variables = {
      DYNAMODB_TABLE                      = var.dynamodb_table_name
      S3_BUCKET                           = var.s3_data_lake_bucket_name
      SNS_TOPIC_ARN                       = var.sns_topic_arn
      ENVIRONMENT                         = var.environment
      TEMPERATURE_ALERT_THRESHOLD_CELSIUS = tostring(var.temperature_alert_threshold_celsius)
    }
  }

  tracing_config {
    mode = "Active"
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-stream-processor"
  })
}

resource "aws_lambda_event_source_mapping" "kinesis_trigger" {
  event_source_arn                   = var.kinesis_stream_arn
  function_name                      = aws_lambda_function.stream_processor.arn
  starting_position                  = var.starting_position
  batch_size                         = var.batch_size
  maximum_batching_window_in_seconds = 5
  parallelization_factor             = 1
  bisect_batch_on_function_error     = true

  maximum_retry_attempts        = 3
  maximum_record_age_in_seconds = 3600
}
