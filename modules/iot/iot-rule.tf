# =====================================================================
# modules/iot/iot-rule.tf
# IoT Topic Rule: SQL query over the MQTT topic filter, forwarding
# every matched message straight into the Kinesis Data Stream for
# real-time processing.
# =====================================================================

resource "aws_iot_topic_rule" "telemetry_to_kinesis" {
  name        = "${replace(var.name_prefix, "-", "_")}_telemetry_to_kinesis"
  description = "Forwards manufacturing telemetry messages to the Kinesis Data Stream"
  enabled     = true
  sql         = "SELECT * FROM '${var.topic_filter}'"
  sql_version = "2016-03-23"

  kinesis {
    role_arn      = var.iot_rule_role_arn
    stream_name   = var.kinesis_stream_name
    partition_key = "$${topic()}"
  }

  tags = var.tags
}
