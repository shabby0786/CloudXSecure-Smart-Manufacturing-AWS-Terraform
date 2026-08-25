# =====================================================================
# modules/glue-athena/athena.tf
# Athena workgroup with its own query-results bucket location inside
# the data lake (analytics/ prefix) and SSE-KMS enforced on results.
# =====================================================================

resource "aws_athena_workgroup" "this" {
  count = var.enabled ? 1 : 0
  name  = "${var.name_prefix}-workgroup"

  configuration {
    enforce_workgroup_configuration    = true
    publish_cloudwatch_metrics_enabled = true

    result_configuration {
      output_location = "s3://${var.s3_data_lake_bucket_name}/analytics/query-results/"

      encryption_configuration {
        encryption_option = "SSE_KMS"
        kms_key_arn       = var.kms_key_arn
      }
    }
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-athena-workgroup"
  })
}
