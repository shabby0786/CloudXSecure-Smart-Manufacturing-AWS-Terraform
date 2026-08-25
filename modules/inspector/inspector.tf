# =====================================================================
# modules/inspector/inspector.tf
# Amazon Inspector v2: continuous vulnerability scanning for EC2
# instances (via SSM agent, no extra install needed since the AMI
# ships with it) and ECR container images, if any are added later.
# =====================================================================

resource "aws_inspector2_enabler" "this" {
  count          = var.enabled ? 1 : 0
  account_ids    = [data.aws_caller_identity.current.account_id]
  resource_types = ["EC2", "ECR"]
}

data "aws_caller_identity" "current" {}

resource "aws_cloudwatch_event_rule" "high_severity_findings" {
  count       = var.enabled ? 1 : 0
  name        = "${var.name_prefix}-inspector-high-severity-findings"
  description = "Routes new HIGH/CRITICAL Inspector findings to the shared SNS alert topic"

  event_pattern = jsonencode({
    source      = ["aws.inspector2"]
    detail-type = ["Inspector2 Finding"]
    detail = {
      severity = ["HIGH", "CRITICAL"]
    }
  })

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-inspector-high-severity-findings"
  })
}

resource "aws_cloudwatch_event_target" "findings_to_sns" {
  count     = var.enabled ? 1 : 0
  rule      = aws_cloudwatch_event_rule.high_severity_findings[0].name
  target_id = "sns"
  arn       = var.sns_topic_arn
}
