# =====================================================================
# modules/kinesis/firehose.tf
# Kinesis Firehose: continuously archives EVERY raw telemetry record
# into the S3 data lake's raw/ prefix, independent of the Lambda
# stream processor (which writes only its calculated/filtered output
# to processed/). This gives the data lake a complete, unprocessed
# record for future re-processing / ML training / compliance.
# =====================================================================

resource "aws_cloudwatch_log_group" "firehose" {
  count             = var.enable_firehose ? 1 : 0
  name              = "/aws/kinesisfirehose/${var.name_prefix}-raw-delivery"
  retention_in_days = var.log_retention_days

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-firehose-log-group"
  })
}

resource "aws_cloudwatch_log_stream" "firehose" {
  count          = var.enable_firehose ? 1 : 0
  name           = "S3Delivery"
  log_group_name = aws_cloudwatch_log_group.firehose[0].name
}

resource "aws_kinesis_firehose_delivery_stream" "raw_to_s3" {
  count       = var.enable_firehose ? 1 : 0
  name        = "${var.name_prefix}-raw-to-s3"
  destination = "extended_s3"

  kinesis_source_configuration {
    kinesis_stream_arn = aws_kinesis_stream.telemetry.arn
    role_arn           = var.firehose_role_arn
  }

  extended_s3_configuration {
    role_arn            = var.firehose_role_arn
    bucket_arn          = var.s3_data_lake_bucket_arn
    prefix              = "raw/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/"
    error_output_prefix = "raw-errors/!{firehose:error-output-type}/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/"

    buffering_interval = var.firehose_buffer_interval_seconds
    buffering_size     = var.firehose_buffer_size_mb

    compression_format = "GZIP"

    cloudwatch_logging_options {
      enabled         = true
      log_group_name  = aws_cloudwatch_log_group.firehose[0].name
      log_stream_name = aws_cloudwatch_log_stream.firehose[0].name
    }
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-raw-to-s3"
  })
}
