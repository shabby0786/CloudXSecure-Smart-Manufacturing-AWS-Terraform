# =====================================================================
# modules/iot/logging.tf
# IoT Core logging to CloudWatch Logs (connection/publish errors,
# rule execution failures) - feeds the SOC's centralized monitoring.
# =====================================================================

resource "aws_iam_role" "iot_logging" {
  name = "${var.name_prefix}-iot-logging-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "iot.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-iot-logging-role"
  })
}

resource "aws_iam_role_policy_attachment" "iot_logging" {
  role       = aws_iam_role.iot_logging.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSIoTLogging"
}

resource "aws_iot_logging_options" "this" {
  default_log_level = "ERROR"
  role_arn          = aws_iam_role.iot_logging.arn
}
