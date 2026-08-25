output "stream_name" {
  description = "Name of the Kinesis Data Stream."
  value       = aws_kinesis_stream.telemetry.name
}

output "stream_arn" {
  description = "ARN of the Kinesis Data Stream."
  value       = aws_kinesis_stream.telemetry.arn
}

output "firehose_delivery_stream_name" {
  description = "Name of the Firehose delivery stream (empty string if disabled)."
  value       = var.enable_firehose ? aws_kinesis_firehose_delivery_stream.raw_to_s3[0].name : ""
}
