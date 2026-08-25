# =====================================================================
# modules/cloudtrail/trail.tf
# Multi-region CloudTrail (management + S3 data events on the data
# lake bucket), also streamed to CloudWatch Logs for real-time
# querying/alerting alongside the rest of the platform's logs.
# =====================================================================

resource "aws_cloudwatch_log_group" "trail" {
  count             = var.enabled ? 1 : 0
  name              = "/aws/cloudtrail/${var.name_prefix}"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_key_arn

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-cloudtrail-log-group"
  })
}

data "aws_iam_policy_document" "trail_cwl_assume_role" {
  count = var.enabled ? 1 : 0

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "trail_cwl" {
  count              = var.enabled ? 1 : 0
  name               = "${var.name_prefix}-cloudtrail-cwl-role"
  assume_role_policy = data.aws_iam_policy_document.trail_cwl_assume_role[0].json

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-cloudtrail-cwl-role"
  })
}

data "aws_iam_policy_document" "trail_cwl_permissions" {
  count = var.enabled ? 1 : 0

  statement {
    effect = "Allow"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]
    resources = ["${aws_cloudwatch_log_group.trail[0].arn}:*"]
  }
}

resource "aws_iam_role_policy" "trail_cwl_permissions" {
  count  = var.enabled ? 1 : 0
  name   = "${var.name_prefix}-cloudtrail-cwl-policy"
  role   = aws_iam_role.trail_cwl[0].id
  policy = data.aws_iam_policy_document.trail_cwl_permissions[0].json
}

resource "aws_cloudtrail" "this" {
  count                         = var.enabled ? 1 : 0
  name                          = "${var.name_prefix}-trail"
  s3_bucket_name                = aws_s3_bucket.trail[0].id
  is_multi_region_trail         = true
  include_global_service_events = true
  enable_log_file_validation    = true
  kms_key_id                    = var.kms_key_arn

  cloud_watch_logs_group_arn = "${aws_cloudwatch_log_group.trail[0].arn}:*"
  cloud_watch_logs_role_arn  = aws_iam_role.trail_cwl[0].arn

  event_selector {
    read_write_type           = "All"
    include_management_events = true
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-trail"
  })

  depends_on = [aws_s3_bucket_policy.trail]
}
