# =====================================================================
# modules/backup/vault.tf
# Encrypted AWS Backup vault + notification wiring.
# =====================================================================

resource "aws_backup_vault" "this" {
  count       = var.enabled ? 1 : 0
  name        = "${var.name_prefix}-backup-vault"
  kms_key_arn = var.kms_key_arn

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-backup-vault"
  })
}

resource "aws_backup_vault_notifications" "this" {
  count               = var.enabled ? 1 : 0
  backup_vault_name   = aws_backup_vault.this[0].name
  sns_topic_arn       = var.sns_topic_arn
  backup_vault_events = ["BACKUP_JOB_FAILED", "RESTORE_JOB_FAILED", "COPY_JOB_FAILED"]
}
