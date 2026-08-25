# =====================================================================
# modules/kinesis/stream.tf
# Kinesis Data Stream ingesting real-time telemetry from AWS IoT Core,
# consumed by both the Lambda stream processor and (optionally)
# Kinesis Firehose for raw archival.
# =====================================================================

resource "aws_kinesis_stream" "telemetry" {
  name             = "${var.name_prefix}-telemetry-stream"
  shard_count      = var.shard_count
  retention_period = var.retention_hours

  encryption_type = "KMS"
  kms_key_id      = var.kms_key_arn

  shard_level_metrics = [
    "IncomingBytes",
    "IncomingRecords",
    "OutgoingBytes",
    "OutgoingRecords",
    "IteratorAgeMilliseconds",
    "WriteProvisionedThroughputExceeded",
    "ReadProvisionedThroughputExceeded",
  ]

  stream_mode_details {
    stream_mode = "PROVISIONED"
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-telemetry-stream"
  })
}
