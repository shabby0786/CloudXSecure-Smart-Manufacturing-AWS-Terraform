# =====================================================================
# modules/backup/plan.tf
# Backup plan + selection covering RDS and DynamoDB. IAM role uses the
# AWS-managed backup/restore policies (least-effort, well-audited
# baseline for a service this standardized).
# =====================================================================

data "aws_iam_policy_document" "backup_assume_role" {
  count = var.enabled ? 1 : 0

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["backup.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "backup" {
  count              = var.enabled ? 1 : 0
  name               = "${var.name_prefix}-backup-role"
  assume_role_policy = data.aws_iam_policy_document.backup_assume_role[0].json

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-backup-role"
  })
}

resource "aws_iam_role_policy_attachment" "backup_service_role" {
  count      = var.enabled ? 1 : 0
  role       = aws_iam_role.backup[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}

resource "aws_iam_role_policy_attachment" "restore_service_role" {
  count      = var.enabled ? 1 : 0
  role       = aws_iam_role.backup[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForRestores"
}

resource "aws_backup_plan" "this" {
  count = var.enabled ? 1 : 0
  name  = "${var.name_prefix}-backup-plan"

  rule {
    rule_name         = "${var.name_prefix}-daily-backup"
    target_vault_name = aws_backup_vault.this[0].name
    schedule          = var.schedule_cron

    lifecycle {
      delete_after = var.retention_days
    }
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-backup-plan"
  })
}

resource "aws_backup_selection" "this" {
  count        = var.enabled ? 1 : 0
  name         = "${var.name_prefix}-backup-selection"
  iam_role_arn = aws_iam_role.backup[0].arn
  plan_id      = aws_backup_plan.this[0].id

  resources = compact([
    var.rds_instance_arn,
    var.dynamodb_table_arn,
  ])
}
