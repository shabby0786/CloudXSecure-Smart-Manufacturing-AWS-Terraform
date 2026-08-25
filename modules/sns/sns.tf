# =====================================================================
# modules/sns/sns.tf
# Single SNS topic used for all platform alerts: Lambda failures,
# CloudWatch alarms, GuardDuty/Security Hub findings, AWS Backup job
# status, and AWS Config compliance changes.
# =====================================================================

resource "aws_sns_topic" "alerts" {
  name              = "${var.name_prefix}-alerts"
  kms_master_key_id = var.kms_key_arn

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-alerts"
  })
}

resource "aws_sns_topic_subscription" "email" {
  count     = length(var.alert_email_addresses)
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email_addresses[count.index]
}
