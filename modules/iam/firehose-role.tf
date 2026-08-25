# =====================================================================
# modules/iam/firehose-role.tf
# Role for Kinesis Firehose to read from the Kinesis Data Stream and
# deliver raw telemetry into the S3 data lake's raw/ prefix.
# =====================================================================

data "aws_iam_policy_document" "firehose_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["firehose.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "firehose" {
  name               = "${var.name_prefix}-firehose-role"
  assume_role_policy = data.aws_iam_policy_document.firehose_assume_role.json

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-firehose-role"
  })
}

data "aws_iam_policy_document" "firehose_permissions" {
  statement {
    sid    = "ReadKinesisStream"
    effect = "Allow"
    actions = [
      "kinesis:DescribeStream",
      "kinesis:GetShardIterator",
      "kinesis:GetRecords",
      "kinesis:ListShards",
    ]
    resources = [var.kinesis_stream_arn]
  }

  statement {
    sid    = "WriteRawToDataLake"
    effect = "Allow"
    actions = [
      "s3:PutObject",
      "s3:GetBucketLocation",
      "s3:ListBucket",
    ]
    resources = [
      var.s3_data_lake_bucket_arn,
      "${var.s3_data_lake_bucket_arn}/raw/*",
    ]
  }

  statement {
    sid    = "UseKmsKey"
    effect = "Allow"
    actions = [
      "kms:Decrypt",
      "kms:GenerateDataKey",
    ]
    resources = [var.kms_key_arn]
  }

  statement {
    sid       = "WriteDeliveryLogs"
    effect    = "Allow"
    actions   = ["logs:PutLogEvents"]
    resources = ["arn:aws:logs:*:*:log-group:/aws/kinesisfirehose/${var.name_prefix}-*:*"]
  }
}

resource "aws_iam_policy" "firehose_permissions" {
  name   = "${var.name_prefix}-firehose-policy"
  policy = data.aws_iam_policy_document.firehose_permissions.json
}

resource "aws_iam_role_policy_attachment" "firehose_permissions" {
  role       = aws_iam_role.firehose.name
  policy_arn = aws_iam_policy.firehose_permissions.arn
}
