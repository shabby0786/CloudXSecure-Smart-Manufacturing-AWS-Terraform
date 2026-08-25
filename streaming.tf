# =====================================================================
# streaming.tf
# Phase 3: Kinesis Data Stream + optional Firehose (raw archival) +
# the Lambda stream processor that consumes the stream in real time.
# =====================================================================

module "kinesis" {
  source = "./modules/kinesis"

  name_prefix                      = local.name_prefix
  shard_count                      = var.kinesis_shard_count
  retention_hours                  = var.kinesis_retention_hours
  kms_key_arn                      = module.kms.key_arn
  enable_firehose                  = var.enable_firehose
  firehose_role_arn                = module.iam.firehose_role_arn
  s3_data_lake_bucket_arn          = module.s3_data_lake.bucket_arn
  firehose_buffer_interval_seconds = var.firehose_buffer_interval_seconds
  firehose_buffer_size_mb          = var.firehose_buffer_size_mb
  log_retention_days               = var.log_retention_days
  tags                             = local.common_tags
}

module "lambda_stream_processor" {
  source = "./modules/lambda"

  name_prefix              = local.name_prefix
  execution_role_arn       = module.iam.lambda_stream_processor_role_arn
  runtime                  = var.lambda_runtime
  memory_size              = var.lambda_memory_size
  timeout                  = var.lambda_timeout
  batch_size               = var.lambda_batch_size
  kms_key_arn              = module.kms.key_arn
  kinesis_stream_arn       = module.kinesis.stream_arn
  s3_data_lake_bucket_name = module.s3_data_lake.bucket_name
  dynamodb_table_name      = module.dynamodb.table_name
  sns_topic_arn            = module.sns.topic_arn
  log_group_name           = module.monitoring.log_group_name
  subnet_ids               = module.vpc.app_subnet_ids
  security_group_ids       = [module.security_groups.lambda_sg_id]
  environment              = var.environment
  tags                     = local.common_tags

  depends_on = [module.monitoring]
}
