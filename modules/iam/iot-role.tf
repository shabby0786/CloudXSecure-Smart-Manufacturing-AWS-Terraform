# =====================================================================
# modules/iam/iot-role.tf
# Role for the AWS IoT Core rule to forward matched telemetry
# messages into the Kinesis Data Stream.
# =====================================================================

data "aws_iam_policy_document" "iot_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["iot.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "iot_rule" {
  name               = "${var.name_prefix}-iot-rule-role"
  assume_role_policy = data.aws_iam_policy_document.iot_assume_role.json

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-iot-rule-role"
  })
}

data "aws_iam_policy_document" "iot_rule_permissions" {
  statement {
    sid       = "PutRecordsToKinesis"
    effect    = "Allow"
    actions   = ["kinesis:PutRecord"]
    resources = [var.kinesis_stream_arn]
  }

  statement {
    # Required because the stream is SSE-KMS encrypted - without this,
    # kinesis:PutRecord succeeds on paper but every call fails at
    # runtime with AccessDeniedException from KMS, not Kinesis, which
    # makes it a confusing failure to diagnose from IAM alone.
    sid       = "UseKmsKeyForEncryptedStream"
    effect    = "Allow"
    actions   = ["kms:GenerateDataKey"]
    resources = [var.kms_key_arn]
  }
}

resource "aws_iam_policy" "iot_rule_permissions" {
  name   = "${var.name_prefix}-iot-rule-policy"
  policy = data.aws_iam_policy_document.iot_rule_permissions.json
}

resource "aws_iam_role_policy_attachment" "iot_rule_permissions" {
  role       = aws_iam_role.iot_rule.name
  policy_arn = aws_iam_policy.iot_rule_permissions.arn
}
