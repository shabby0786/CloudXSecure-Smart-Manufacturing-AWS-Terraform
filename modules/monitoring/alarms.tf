# =====================================================================
# modules/monitoring/alarms.tf
# Baseline CloudWatch Alarms across the streaming, compute, and
# database layers, all notifying the shared SNS topic.
# =====================================================================

resource "aws_cloudwatch_metric_alarm" "lambda_errors" {
  alarm_name          = "${var.name_prefix}-lambda-errors-high"
  alarm_description   = "Triggers when the stream-processor Lambda errors exceed the threshold."
  namespace           = "AWS/Lambda"
  metric_name         = "Errors"
  dimensions          = { FunctionName = var.lambda_function_name }
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = var.lambda_error_alarm_threshold
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"

  alarm_actions = [var.sns_topic_arn]
  ok_actions    = [var.sns_topic_arn]

  tags = merge(var.tags, { Name = "${var.name_prefix}-lambda-errors-high" })
}

resource "aws_cloudwatch_metric_alarm" "lambda_throttles" {
  alarm_name          = "${var.name_prefix}-lambda-throttles"
  alarm_description   = "Triggers when the stream-processor Lambda is being throttled."
  namespace           = "AWS/Lambda"
  metric_name         = "Throttles"
  dimensions          = { FunctionName = var.lambda_function_name }
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"

  alarm_actions = [var.sns_topic_arn]

  tags = merge(var.tags, { Name = "${var.name_prefix}-lambda-throttles" })
}

resource "aws_cloudwatch_metric_alarm" "kinesis_iterator_age" {
  alarm_name          = "${var.name_prefix}-kinesis-consumer-lag"
  alarm_description   = "Triggers when the Kinesis consumer (Lambda) falls behind, indicating processing lag."
  namespace           = "AWS/Kinesis"
  metric_name         = "GetRecords.IteratorAgeMilliseconds"
  dimensions          = { StreamName = var.kinesis_stream_name }
  statistic           = "Maximum"
  period              = 300
  evaluation_periods  = 2
  threshold           = var.kinesis_iterator_age_threshold_ms
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"

  alarm_actions = [var.sns_topic_arn]

  tags = merge(var.tags, { Name = "${var.name_prefix}-kinesis-consumer-lag" })
}

resource "aws_cloudwatch_metric_alarm" "dynamodb_throttles" {
  alarm_name          = "${var.name_prefix}-dynamodb-throttled-requests"
  alarm_description   = "Triggers when DynamoDB writes are being throttled."
  namespace           = "AWS/DynamoDB"
  metric_name         = "WriteThrottleEvents"
  dimensions          = { TableName = var.dynamodb_table_name }
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"

  alarm_actions = [var.sns_topic_arn]

  tags = merge(var.tags, { Name = "${var.name_prefix}-dynamodb-throttled-requests" })
}

resource "aws_cloudwatch_metric_alarm" "rds_high_cpu" {
  count               = var.rds_enabled ? 1 : 0
  alarm_name          = "${var.name_prefix}-rds-cpu-high"
  alarm_description   = "Triggers when RDS CPU utilization is sustained above 80%."
  namespace           = "AWS/RDS"
  metric_name         = "CPUUtilization"
  dimensions          = { DBInstanceIdentifier = var.rds_instance_id }
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 3
  threshold           = 80
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"

  alarm_actions = [var.sns_topic_arn]

  tags = merge(var.tags, { Name = "${var.name_prefix}-rds-cpu-high" })
}

resource "aws_cloudwatch_metric_alarm" "rds_low_storage" {
  count               = var.rds_enabled ? 1 : 0
  alarm_name          = "${var.name_prefix}-rds-storage-low"
  alarm_description   = "Triggers when RDS free storage space drops below 2GB."
  namespace           = "AWS/RDS"
  metric_name         = "FreeStorageSpace"
  dimensions          = { DBInstanceIdentifier = var.rds_instance_id }
  statistic           = "Minimum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 2147483648 # 2 GiB in bytes
  comparison_operator = "LessThanThreshold"
  treat_missing_data  = "notBreaching"

  alarm_actions = [var.sns_topic_arn]

  tags = merge(var.tags, { Name = "${var.name_prefix}-rds-storage-low" })
}

resource "aws_cloudwatch_metric_alarm" "alb_5xx" {
  count               = var.compute_enabled ? 1 : 0
  alarm_name          = "${var.name_prefix}-alb-5xx-high"
  alarm_description   = "Triggers when the ALB (or its targets) return an elevated rate of 5xx errors."
  namespace           = "AWS/ApplicationELB"
  metric_name         = "HTTPCode_Target_5XX_Count"
  dimensions          = { LoadBalancer = var.alb_arn_suffix }
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 10
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"

  alarm_actions = [var.sns_topic_arn]

  tags = merge(var.tags, { Name = "${var.name_prefix}-alb-5xx-high" })
}
