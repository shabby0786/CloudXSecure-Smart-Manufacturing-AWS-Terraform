# =====================================================================
# modules/config/rules.tf
# Baseline AWS Config managed rules for continuous compliance
# evaluation across the account.
# =====================================================================

resource "aws_config_config_rule" "s3_bucket_public_read_prohibited" {
  count = var.enabled ? 1 : 0
  name  = "${var.name_prefix}-s3-bucket-public-read-prohibited"

  source {
    owner             = "AWS"
    source_identifier = "S3_BUCKET_PUBLIC_READ_PROHIBITED"
  }

  depends_on = [aws_config_configuration_recorder.this]
}

resource "aws_config_config_rule" "encrypted_volumes" {
  count = var.enabled ? 1 : 0
  name  = "${var.name_prefix}-encrypted-volumes"

  source {
    owner             = "AWS"
    source_identifier = "ENCRYPTED_VOLUMES"
  }

  depends_on = [aws_config_configuration_recorder.this]
}

resource "aws_config_config_rule" "rds_storage_encrypted" {
  count = var.enabled ? 1 : 0
  name  = "${var.name_prefix}-rds-storage-encrypted"

  source {
    owner             = "AWS"
    source_identifier = "RDS_STORAGE_ENCRYPTED"
  }

  depends_on = [aws_config_configuration_recorder.this]
}

resource "aws_config_config_rule" "iam_password_policy" {
  count = var.enabled ? 1 : 0
  name  = "${var.name_prefix}-iam-password-policy"

  source {
    owner             = "AWS"
    source_identifier = "IAM_PASSWORD_POLICY"
  }

  depends_on = [aws_config_configuration_recorder.this]
}

resource "aws_config_config_rule" "cloudtrail_enabled" {
  count = var.enabled ? 1 : 0
  name  = "${var.name_prefix}-cloudtrail-enabled"

  source {
    owner             = "AWS"
    source_identifier = "CLOUD_TRAIL_ENABLED"
  }

  depends_on = [aws_config_configuration_recorder.this]
}
