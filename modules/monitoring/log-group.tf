# =====================================================================
# modules/monitoring/log-group.tf
# CloudWatch Log Group for the stream-processor Lambda, created here
# (not inside the lambda module) so the IAM module can scope logging
# permissions to its exact ARN before the function itself exists.
# =====================================================================

resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/${var.name_prefix}-stream-processor"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_key_arn

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-lambda-log-group"
  })
}
