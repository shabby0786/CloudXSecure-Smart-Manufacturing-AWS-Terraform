# =====================================================================
# compliance.tf
# Phase 6 (audit trail) + ongoing compliance: CloudTrail (API audit
# log) and AWS Config (configuration compliance recording + managed
# rules).
# =====================================================================

module "cloudtrail" {
  source = "./modules/cloudtrail"

  name_prefix        = local.name_prefix
  kms_key_arn        = module.kms.key_arn
  log_retention_days = var.log_retention_days
  enabled            = var.enable_cloudtrail
  tags               = local.common_tags
}

module "config" {
  source = "./modules/config"

  name_prefix   = local.name_prefix
  kms_key_arn   = module.kms.key_arn
  sns_topic_arn = module.sns.topic_arn
  enabled       = var.enable_config
  tags          = local.common_tags
}
