# =====================================================================
# iot.tf
# Phase 3: AWS IoT Core - device policy, topic rule forwarding
# telemetry into Kinesis, and IoT logging.
# =====================================================================

module "iot" {
  source = "./modules/iot"

  name_prefix         = local.name_prefix
  topic_filter        = var.iot_topic_filter
  kinesis_stream_name = module.kinesis.stream_name
  iot_rule_role_arn   = module.iam.iot_rule_role_arn
  tags                = local.common_tags
}
