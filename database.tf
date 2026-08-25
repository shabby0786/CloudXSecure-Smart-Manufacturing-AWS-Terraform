# =====================================================================
# database.tf
# Phase 4: DynamoDB (real-time machine metrics) + RDS (MES/ERP-style
# relational data, optional via enable_rds for cost control).
# =====================================================================

module "dynamodb" {
  source = "./modules/dynamodb"

  name_prefix    = local.name_prefix
  billing_mode   = var.dynamodb_billing_mode
  read_capacity  = var.dynamodb_read_capacity
  write_capacity = var.dynamodb_write_capacity
  kms_key_arn    = module.kms.key_arn
  tags           = local.common_tags
}

module "rds" {
  source = "./modules/rds"

  name_prefix           = local.name_prefix
  vpc_id                = module.vpc.vpc_id
  db_subnet_ids         = module.vpc.db_subnet_ids
  db_security_group_id  = module.security_groups.db_sg_id
  engine                = var.rds_engine
  engine_version        = var.rds_engine_version
  instance_class        = var.rds_instance_class
  allocated_storage     = var.rds_allocated_storage
  multi_az              = var.rds_multi_az
  backup_retention_days = var.rds_backup_retention_days
  master_username       = var.rds_master_username
  database_name         = local.name_prefix_underscored
  kms_key_arn           = module.kms.key_arn
  enabled               = var.enable_rds
  tags                  = local.common_tags
}
