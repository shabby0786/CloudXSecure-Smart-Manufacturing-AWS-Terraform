# =====================================================================
# backup.tf
# Phase 8: AWS Backup / DR - covers RDS and DynamoDB on a daily
# schedule with a configurable retention window.
# =====================================================================

module "backup" {
  source = "./modules/backup"

  name_prefix        = local.name_prefix
  kms_key_arn        = module.kms.key_arn
  sns_topic_arn      = module.sns.topic_arn
  retention_days     = var.backup_retention_days
  schedule_cron      = var.backup_schedule_cron
  rds_instance_arn   = var.enable_rds ? module.rds.db_instance_arn : ""
  dynamodb_table_arn = module.dynamodb.table_arn
  enabled            = var.enable_backup
  tags               = local.common_tags
}
