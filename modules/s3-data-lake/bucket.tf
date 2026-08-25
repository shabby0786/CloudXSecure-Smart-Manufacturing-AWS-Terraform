# =====================================================================
# modules/s3-data-lake/bucket.tf
# S3 data lake bucket with 3 logical prefixes:
#   raw/        - untouched telemetry, written by Firehose
#   processed/  - filtered/aggregated output, written by the Lambda
#                 stream processor
#   analytics/  - Athena query result location
# Versioned, SSE-KMS encrypted, public access fully blocked.
# =====================================================================

resource "random_id" "suffix" {
  byte_length = 3
}

resource "aws_s3_bucket" "data_lake" {
  bucket = "${var.name_prefix}-data-lake-${random_id.suffix.hex}"

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-data-lake"
  })
}

resource "aws_s3_bucket_versioning" "data_lake" {
  bucket = aws_s3_bucket.data_lake.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "data_lake" {
  bucket = aws_s3_bucket.data_lake.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.kms_key_arn
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_public_access_block" "data_lake" {
  bucket = aws_s3_bucket.data_lake.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
