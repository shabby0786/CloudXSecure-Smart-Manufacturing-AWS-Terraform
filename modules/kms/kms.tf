# =====================================================================
# modules/kms/kms.tf
# Single customer-managed KMS key used to encrypt every data store in
# the project: S3, DynamoDB, RDS, Kinesis, Firehose, CloudWatch Logs,
# SNS, EBS volumes, CloudTrail, AWS Config, and AWS Backup.
#
# Most services (Lambda, EC2, Firehose, Glue) reach this key through
# their OWN IAM role's permissions (see modules/iam/*.tf) - the
# "Enable IAM User Permissions" statement below is what allows that
# IAM-policy-based delegation to work at all.
#
# A handful of services call KMS AS A SERVICE PRINCIPAL on your behalf
# (not through a role you control) and AWS's own documentation
# requires an explicit key-policy statement for each: CloudWatch Logs,
# SNS, CloudTrail, AWS Config, and AWS Backup. Without these, the
# service-linked encryption calls fail with AccessDenied even though
# every IAM role looks correctly configured - this is the single most
# common "why won't my encrypted trail/vault/config-recorder deploy"
# mistake with a shared CMK.
# =====================================================================

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

resource "aws_kms_key" "this" {
  description             = "CMK for ${var.name_prefix} smart manufacturing platform"
  deletion_window_in_days = var.deletion_window_in_days
  enable_key_rotation     = true

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "EnableIAMUserPermissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "AllowCloudWatchLogsUseOfKey"
        Effect = "Allow"
        Principal = {
          Service = "logs.${data.aws_region.current.name}.amazonaws.com"
        }
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:DescribeKey",
        ]
        Resource = "*"
      },
      {
        Sid    = "AllowSNSUseOfKey"
        Effect = "Allow"
        Principal = {
          Service = "sns.amazonaws.com"
        }
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey*",
        ]
        Resource = "*"
      },
      {
        # Matches AWS's documented CloudTrail + KMS key policy
        # requirements (encrypt log files on delivery, describe the
        # key, and allow account principals to decrypt trail logs
        # they're entitled to read).
        Sid    = "AllowCloudTrailToEncryptLogs"
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action   = "kms:GenerateDataKey*"
        Resource = "*"
        Condition = {
          StringLike = {
            "kms:EncryptionContext:aws:cloudtrail:arn" = "arn:aws:cloudtrail:*:${data.aws_caller_identity.current.account_id}:trail/*"
          }
        }
      },
      {
        Sid    = "AllowCloudTrailToDescribeKey"
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action   = "kms:DescribeKey"
        Resource = "*"
      },
      {
        Sid    = "AllowConfigUseOfKey"
        Effect = "Allow"
        Principal = {
          Service = "config.amazonaws.com"
        }
        Action = [
          "kms:GenerateDataKey*",
          "kms:Decrypt",
          "kms:DescribeKey",
        ]
        Resource = "*"
      },
      {
        # AWS Backup uses the KMS grant mechanism (kms:CreateGrant)
        # to let the backup service read/write vault contents on
        # your behalf, in addition to the basic crypto actions.
        Sid    = "AllowBackupUseOfKey"
        Effect = "Allow"
        Principal = {
          Service = "backup.amazonaws.com"
        }
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey*",
          "kms:DescribeKey",
          "kms:CreateGrant",
        ]
        Resource = "*"
        Condition = {
          Bool = {
            "kms:GrantIsForAWSResource" = "true"
          }
        }
      },
    ]
  })

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-kms-key"
  })
}

resource "aws_kms_alias" "this" {
  name          = "alias/${var.name_prefix}-key"
  target_key_id = aws_kms_key.this.key_id
}
