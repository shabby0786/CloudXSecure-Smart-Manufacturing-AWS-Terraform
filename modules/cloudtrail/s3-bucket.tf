# =====================================================================
# modules/cloudtrail/s3-bucket.tf
# Dedicated, private, encrypted S3 bucket for CloudTrail logs - kept
# separate from the data lake bucket so audit logs have their own
# lifecycle/retention and access boundary.
# =====================================================================

resource "random_id" "suffix" {
  count       = var.enabled ? 1 : 0
  byte_length = 3
}

resource "aws_s3_bucket" "trail" {
  count  = var.enabled ? 1 : 0
  bucket = "${var.name_prefix}-cloudtrail-${random_id.suffix[0].hex}"

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-cloudtrail"
  })
}

resource "aws_s3_bucket_versioning" "trail" {
  count  = var.enabled ? 1 : 0
  bucket = aws_s3_bucket.trail[0].id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "trail" {
  count  = var.enabled ? 1 : 0
  bucket = aws_s3_bucket.trail[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.kms_key_arn
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_public_access_block" "trail" {
  count  = var.enabled ? 1 : 0
  bucket = aws_s3_bucket.trail[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "trail" {
  count  = var.enabled ? 1 : 0
  bucket = aws_s3_bucket.trail[0].id

  rule {
    id     = "archive-old-trail-logs"
    status = "Enabled"

    filter {}

    transition {
      days          = 365
      storage_class = "GLACIER"
    }
  }
}

data "aws_iam_policy_document" "trail_bucket_policy" {
  count = var.enabled ? 1 : 0

  statement {
    sid    = "AWSCloudTrailAclCheck"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }

    actions   = ["s3:GetBucketAcl"]
    resources = [aws_s3_bucket.trail[0].arn]
  }

  statement {
    sid    = "AWSCloudTrailWrite"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }

    actions   = ["s3:PutObject"]
    resources = ["${aws_s3_bucket.trail[0].arn}/AWSLogs/*"]

    condition {
      test     = "StringEquals"
      variable = "s3:x-amz-acl"
      values   = ["bucket-owner-full-control"]
    }
  }
}

resource "aws_s3_bucket_policy" "trail" {
  count  = var.enabled ? 1 : 0
  bucket = aws_s3_bucket.trail[0].id
  policy = data.aws_iam_policy_document.trail_bucket_policy[0].json
}
