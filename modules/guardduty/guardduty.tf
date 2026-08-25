# =====================================================================
# modules/guardduty/guardduty.tf
# Amazon GuardDuty threat detection, with S3 protection and Kubernetes
# protection features enabled (Kubernetes protection is a no-op cost-
# wise if no EKS clusters exist, but keeps the detector ready if one
# is added later per docs/Architecture.md's compute extension notes).
# Findings are routed to the shared SNS topic via EventBridge.
# =====================================================================

resource "aws_guardduty_detector" "this" {
  count  = var.enabled ? 1 : 0
  enable = true

  finding_publishing_frequency = var.finding_publishing_frequency

  datasources {
    s3_logs {
      enable = true
    }
    kubernetes {
      audit_logs {
        enable = false # no EKS in this deployment by default; flip on if EKS is added
      }
    }
    malware_protection {
      scan_ec2_instance_with_findings {
        ebs_volumes {
          enable = true
        }
      }
    }
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-guardduty"
  })
}

resource "aws_cloudwatch_event_rule" "guardduty_findings" {
  count       = var.enabled ? 1 : 0
  name        = "${var.name_prefix}-guardduty-findings"
  description = "Routes all GuardDuty findings to the shared SNS alert topic"

  event_pattern = jsonencode({
    source      = ["aws.guardduty"]
    detail-type = ["GuardDuty Finding"]
  })

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-guardduty-findings"
  })
}

resource "aws_cloudwatch_event_target" "guardduty_to_sns" {
  count     = var.enabled ? 1 : 0
  rule      = aws_cloudwatch_event_rule.guardduty_findings[0].name
  target_id = "sns"
  arn       = var.sns_topic_arn
}
