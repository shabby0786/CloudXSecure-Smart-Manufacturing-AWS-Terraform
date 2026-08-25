# =====================================================================
# analytics.tf
# Phase 4: Glue Data Catalog (crawler over processed/) + Athena
# workgroup for ad-hoc SQL analytics over the data lake.
# =====================================================================

module "glue_athena" {
  source = "./modules/glue-athena"

  name_prefix              = local.name_prefix
  name_prefix_underscored  = local.name_prefix_underscored
  s3_data_lake_bucket_name = module.s3_data_lake.bucket_name
  s3_data_lake_bucket_arn  = module.s3_data_lake.bucket_arn
  kms_key_arn              = module.kms.key_arn
  enabled                  = var.enable_analytics
  tags                     = local.common_tags
}
