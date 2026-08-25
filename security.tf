# =====================================================================
# security.tf
# Phase 2 (encryption) + Phase 7 (threat detection): KMS, GuardDuty,
# Security Hub, Amazon Inspector. (AWS WAF lives inside the compute
# module since it attaches directly to the ALB; AWS Config and
# CloudTrail live in compliance.tf.)
# =====================================================================

module "kms" {
  source = "./modules/kms"

  name_prefix             = local.name_prefix
  deletion_window_in_days = var.kms_deletion_window_days
  tags                    = local.common_tags
}

module "guardduty" {
  source = "./modules/guardduty"

  name_prefix   = local.name_prefix
  sns_topic_arn = module.sns.topic_arn
  enabled       = var.enable_guardduty
  tags          = local.common_tags
}

module "security_hub" {
  source = "./modules/security-hub"

  name_prefix           = local.name_prefix
  sns_topic_arn         = module.sns.topic_arn
  enabled               = var.enable_security_hub
  guardduty_detector_id = module.guardduty.detector_id
  tags                  = local.common_tags
}

module "inspector" {
  source = "./modules/inspector"

  name_prefix   = local.name_prefix
  sns_topic_arn = module.sns.topic_arn
  enabled       = var.enable_inspector
  tags          = local.common_tags
}
