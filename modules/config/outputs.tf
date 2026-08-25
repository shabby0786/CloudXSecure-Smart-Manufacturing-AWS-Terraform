output "recorder_name" {
  description = "Name of the AWS Config configuration recorder (empty string if disabled)."
  value       = var.enabled ? aws_config_configuration_recorder.this[0].name : ""
}

output "config_bucket_name" {
  description = "Name of the AWS Config S3 bucket (empty string if disabled)."
  value       = var.enabled ? aws_s3_bucket.config[0].id : ""
}
