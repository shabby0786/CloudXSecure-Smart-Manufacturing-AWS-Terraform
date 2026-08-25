# =====================================================================
# modules/monitoring/dashboard.tf
# Single CloudWatch Dashboard covering the streaming, compute, and
# database layers.
# =====================================================================

resource "aws_cloudwatch_dashboard" "this" {
  dashboard_name = "${var.name_prefix}-platform-dashboard"

  dashboard_body = jsonencode({
    widgets = concat(
      [
        {
          type   = "metric"
          x      = 0
          y      = 0
          width  = 12
          height = 6
          properties = {
            title  = "Lambda Invocations / Errors / Throttles"
            view   = "timeSeries"
            region = var.aws_region
            metrics = [
              ["AWS/Lambda", "Invocations", "FunctionName", var.lambda_function_name],
              ["AWS/Lambda", "Errors", "FunctionName", var.lambda_function_name],
              ["AWS/Lambda", "Throttles", "FunctionName", var.lambda_function_name],
            ]
            period = 300
          }
        },
        {
          type   = "metric"
          x      = 12
          y      = 0
          width  = 12
          height = 6
          properties = {
            title  = "Kinesis Stream Throughput"
            view   = "timeSeries"
            region = var.aws_region
            metrics = [
              ["AWS/Kinesis", "IncomingRecords", "StreamName", var.kinesis_stream_name],
              ["AWS/Kinesis", "GetRecords.Records", "StreamName", var.kinesis_stream_name],
            ]
            period = 300
          }
        },
        {
          type   = "metric"
          x      = 0
          y      = 6
          width  = 12
          height = 6
          properties = {
            title  = "Custom: Readings Processed by Type"
            view   = "timeSeries"
            region = var.aws_region
            metrics = [
              ["CloudXSecure/Manufacturing", "ReadingsByType", "MetricType", "TEMPERATURE"],
              ["CloudXSecure/Manufacturing", "ReadingsByType", "MetricType", "VIBRATION"],
              ["CloudXSecure/Manufacturing", "ReadingsByType", "MetricType", "PRESSURE"],
            ]
            stat   = "Sum"
            period = 300
          }
        },
        {
          type   = "metric"
          x      = 12
          y      = 6
          width  = 12
          height = 6
          properties = {
            title  = "DynamoDB Capacity & Throttling"
            view   = "timeSeries"
            region = var.aws_region
            metrics = [
              ["AWS/DynamoDB", "ConsumedWriteCapacityUnits", "TableName", var.dynamodb_table_name],
              ["AWS/DynamoDB", "WriteThrottleEvents", "TableName", var.dynamodb_table_name],
            ]
            period = 300
          }
        },
      ],
      var.compute_enabled ? [
        {
          type   = "metric"
          x      = 0
          y      = 12
          width  = 12
          height = 6
          properties = {
            title  = "ALB Requests & Target Health"
            view   = "timeSeries"
            region = var.aws_region
            metrics = [
              ["AWS/ApplicationELB", "RequestCount", "LoadBalancer", var.alb_arn_suffix],
              ["AWS/ApplicationELB", "HTTPCode_Target_5XX_Count", "LoadBalancer", var.alb_arn_suffix],
            ]
            period = 300
          }
        }
      ] : [],
      var.rds_enabled ? [
        {
          type   = "metric"
          x      = 12
          y      = 12
          width  = 12
          height = 6
          properties = {
            title  = "RDS CPU & Storage"
            view   = "timeSeries"
            region = var.aws_region
            metrics = [
              ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", var.rds_instance_id],
              ["AWS/RDS", "FreeStorageSpace", "DBInstanceIdentifier", var.rds_instance_id],
            ]
            period = 300
          }
        }
      ] : [],
    )
  })
}
