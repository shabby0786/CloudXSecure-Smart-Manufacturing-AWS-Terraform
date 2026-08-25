# =====================================================================
# storage.tf
# Phase 3: S3 Data Lake (raw/, processed/, analytics/ prefixes).
# =====================================================================

module "s3_data_lake" {
  source = "./modules/s3-data-lake"

  name_prefix             = local.name_prefix
  kms_key_arn             = module.kms.key_arn
  glacier_transition_days = var.s3_glacier_transition_days
  expiration_days         = var.s3_expiration_days
  tags                    = local.common_tags
}
