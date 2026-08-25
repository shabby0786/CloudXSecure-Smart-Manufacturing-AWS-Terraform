# =====================================================================
# modules/security-hub/security-hub.tf
# AWS Security Hub with the AWS Foundational Security Best Practices
# standard enabled - aggregates findings from GuardDuty, Config,
# Inspector, and Security Hub's own checks into one place. New
# findings route to the shared SNS topic via EventBridge.
# =====================================================================

resource "aws_securityhub_account" "this" {
  count = var.enabled ? 1 : 0

  auto_enable_controls = true
}

resource "aws_securityhub_standards_subscription" "fsbp" {
  count         = var.enabled ? 1 : 0
  standards_arn = "arn:aws:securityhub:::ruleset/finding-format/aws-foundational-security-best-practices/v/1.0.0"

  depends_on = [aws_securityhub_account.this]
}

resource "aws_cloudwatch_event_rule" "new_findings" {
  count       = var.enabled ? 1 : 0
  name        = "${var.name_prefix}-securityhub-new-findings"
  description = "Routes new/updated Security Hub findings (HIGH or CRITICAL severity) to the shared SNS alert topic"

  event_pattern = jsonencode({
    source      = ["aws.securityhub"]
    detail-type = ["Security Hub Findings - Imported"]
    detail = {
      findings = {
        Severity = {
          Label = ["HIGH", "CRITICAL"]
        }
        RecordState = ["ACTIVE"]
      }
    }
  })

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-securityhub-new-findings"
  })
}

resource "aws_cloudwatch_event_target" "findings_to_sns" {
  count     = var.enabled ? 1 : 0
  rule      = aws_cloudwatch_event_rule.new_findings[0].name
  target_id = "sns"
  arn       = var.sns_topic_arn
}
