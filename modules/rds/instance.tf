# =====================================================================
# modules/rds/instance.tf
# RDS instance for MES/ERP-style relational data. The master password
# is auto-generated and auto-rotated by RDS itself into AWS Secrets
# Manager (manage_master_user_password = true) - it is never set,
# seen, or stored by Terraform in any form, plaintext or otherwise.
# =====================================================================

resource "aws_db_instance" "this" {
  count      = var.enabled ? 1 : 0
  identifier = "${var.name_prefix}-db"

  engine         = var.engine
  engine_version = var.engine_version
  instance_class = var.instance_class

  allocated_storage = var.allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true
  kms_key_id        = var.kms_key_arn

  db_name  = var.database_name
  username = var.master_username

  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.this[0].name
  vpc_security_group_ids = [var.db_security_group_id]

  multi_az                = var.multi_az
  backup_retention_period = var.backup_retention_days
  backup_window           = "17:00-18:00" # UTC, low-traffic window
  maintenance_window      = "sun:18:30-sun:19:30"

  deletion_protection       = var.multi_az # treat multi_az as a proxy for "this is prod"
  skip_final_snapshot       = !var.multi_az
  final_snapshot_identifier = var.multi_az ? "${var.name_prefix}-db-final-snapshot" : null
  copy_tags_to_snapshot     = true

  enabled_cloudwatch_logs_exports = ["postgresql", "upgrade"]

  auto_minor_version_upgrade = true

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-db"
  })
}
