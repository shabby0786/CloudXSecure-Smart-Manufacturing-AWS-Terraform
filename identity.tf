# =====================================================================
# identity.tf
# Phase 2: IAM roles for every service that needs one - Lambda, EC2,
# Firehose, IoT rule. References RDS's auto-managed credential secret
# ARN (database.tf), so Terraform sequences this after database.tf
# automatically even though the file itself is named/ordered earlier.
# =====================================================================

module "iam" {
  source = "./modules/iam"

  name_prefix                = local.name_prefix
  kinesis_stream_arn         = module.kinesis.stream_arn
  s3_data_lake_bucket_arn    = module.s3_data_lake.bucket_arn
  dynamodb_table_arn         = module.dynamodb.table_arn
  sns_topic_arn              = module.sns.topic_arn
  kms_key_arn                = module.kms.key_arn
  rds_master_user_secret_arn = module.rds.master_user_secret_arn
  tags                       = local.common_tags
}
