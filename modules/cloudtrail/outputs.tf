output "trail_arn" {
  description = "ARN of the CloudTrail trail (empty string if disabled)."
  value       = var.enabled ? aws_cloudtrail.this[0].arn : ""
}

output "trail_bucket_name" {
  description = "Name of the CloudTrail S3 bucket (empty string if disabled)."
  value       = var.enabled ? aws_s3_bucket.trail[0].id : ""
}

output "log_group_arn" {
  description = "ARN of the CloudTrail CloudWatch Log Group (empty string if disabled)."
  value       = var.enabled ? aws_cloudwatch_log_group.trail[0].arn : ""
}
