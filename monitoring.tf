# =====================================================================
# monitoring.tf
# Phase 6: SNS alert topic, the Lambda CloudWatch Log Group, alarms,
# and the platform dashboard.
#
# NOTE: lambda_function_name below is a COMPUTED STRING matching the
# naming convention in modules/lambda (not module.lambda_stream_processor.
# function_name) - this deliberately avoids a circular dependency,
# since the Lambda function itself depends on this module's log group
# existing first (see streaming.tf's `depends_on = [module.monitoring]`).
# =====================================================================

module "sns" {
  source = "./modules/sns"

  name_prefix           = local.name_prefix
  alert_email_addresses = var.alert_email_addresses
  kms_key_arn           = module.kms.key_arn
  tags                  = local.common_tags
}

module "monitoring" {
  source = "./modules/monitoring"

  name_prefix                       = local.name_prefix
  aws_region                        = var.aws_region
  log_retention_days                = var.log_retention_days
  kms_key_arn                       = module.kms.key_arn
  lambda_function_name              = "${local.name_prefix}-stream-processor"
  kinesis_stream_name               = module.kinesis.stream_name
  dynamodb_table_name               = module.dynamodb.table_name
  sns_topic_arn                     = module.sns.topic_arn
  rds_enabled                       = var.enable_rds
  rds_instance_id                   = var.enable_rds ? module.rds.db_instance_id : ""
  compute_enabled                   = var.enable_compute
  alb_arn_suffix                    = var.enable_compute ? module.compute.alb_arn_suffix : ""
  asg_name                          = var.enable_compute ? module.compute.asg_name : ""
  lambda_error_alarm_threshold      = var.lambda_error_alarm_threshold
  kinesis_iterator_age_threshold_ms = var.kinesis_iterator_age_threshold_ms
  tags                              = local.common_tags
}
