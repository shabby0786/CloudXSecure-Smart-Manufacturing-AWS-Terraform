output "bucket_name" {
  description = "Name of the S3 data lake bucket."
  value       = aws_s3_bucket.data_lake.id
}

output "bucket_arn" {
  description = "ARN of the S3 data lake bucket."
  value       = aws_s3_bucket.data_lake.arn
}

output "access_logs_bucket_name" {
  description = "Name of the dedicated S3 access-log bucket (SSE-S3, not the shared KMS key - see logging.tf for why)."
  value       = aws_s3_bucket.access_logs.id
}
