# =====================================================================
# modules/glue-athena/glue-catalog.tf
# Glue Data Catalog database + crawler over the S3 data lake's
# processed/ prefix, so Athena can query processed telemetry as
# structured tables without a separate ETL pipeline.
# =====================================================================

resource "aws_glue_catalog_database" "data_lake" {
  count = var.enabled ? 1 : 0
  name  = "${var.name_prefix_underscored}_data_lake"
}

data "aws_iam_policy_document" "glue_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["glue.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "glue_crawler" {
  count              = var.enabled ? 1 : 0
  name               = "${var.name_prefix}-glue-crawler-role"
  assume_role_policy = data.aws_iam_policy_document.glue_assume_role.json

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-glue-crawler-role"
  })
}

resource "aws_iam_role_policy_attachment" "glue_service_role" {
  count      = var.enabled ? 1 : 0
  role       = aws_iam_role.glue_crawler[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
}

data "aws_iam_policy_document" "glue_s3_and_kms" {
  statement {
    sid    = "ReadProcessedPrefix"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:ListBucket",
    ]
    resources = [
      var.s3_data_lake_bucket_arn,
      "${var.s3_data_lake_bucket_arn}/processed/*",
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
}

resource "aws_iam_policy" "glue_s3_and_kms" {
  count  = var.enabled ? 1 : 0
  name   = "${var.name_prefix}-glue-crawler-s3-kms-policy"
  policy = data.aws_iam_policy_document.glue_s3_and_kms.json
}

resource "aws_iam_role_policy_attachment" "glue_s3_and_kms" {
  count      = var.enabled ? 1 : 0
  role       = aws_iam_role.glue_crawler[0].name
  policy_arn = aws_iam_policy.glue_s3_and_kms[0].arn
}

resource "aws_glue_crawler" "processed_telemetry" {
  count         = var.enabled ? 1 : 0
  name          = "${var.name_prefix}-processed-telemetry-crawler"
  role          = aws_iam_role.glue_crawler[0].arn
  database_name = aws_glue_catalog_database.data_lake[0].name

  s3_target {
    path = "s3://${var.s3_data_lake_bucket_name}/processed/"
  }

  # Run nightly - processed data doesn't need real-time schema
  # discovery, and this keeps Glue crawler costs minimal.
  schedule = "cron(0 2 * * ? *)"

  schema_change_policy {
    update_behavior = "UPDATE_IN_DATABASE"
    delete_behavior = "LOG"
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-processed-telemetry-crawler"
  })
}
