# =====================================================================
# modules/s3-data-lake/logging.tf
# Dedicated S3 access-log bucket for the data lake.
#
# IMPORTANT: S3 server access logging does NOT support delivering logs
# to a bucket with default SSE-KMS encryption - AWS silently fails to
# deliver logs in that case. Since the data lake bucket itself uses
# the project's shared KMS key, logs cannot be self-delivered into it
# (or into any other SSE-KMS bucket in this project). This dedicated
# bucket therefore intentionally uses SSE-S3 (AES256) instead of the
# shared CMK - that is a requirement of the S3 Log Delivery group, not
# a lesser security choice for this specific bucket (log objects
# contain request metadata, not telemetry/customer data).
# =====================================================================

resource "aws_s3_bucket" "access_logs" {
  bucket = "${var.name_prefix}-data-lake-logs-${random_id.suffix.hex}"

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-data-lake-logs"
  })
}

resource "aws_s3_bucket_server_side_encryption_configuration" "access_logs" {
  bucket = aws_s3_bucket.access_logs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "access_logs" {
  bucket = aws_s3_bucket.access_logs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "access_logs" {
  bucket = aws_s3_bucket.access_logs.id

  rule {
    id     = "expire-old-access-logs"
    status = "Enabled"

    filter {}

    expiration {
      days = 365
    }
  }
}

resource "aws_s3_bucket_logging" "data_lake" {
  bucket        = aws_s3_bucket.data_lake.id
  target_bucket = aws_s3_bucket.access_logs.id
  target_prefix = "data-lake-access-logs/"
}
