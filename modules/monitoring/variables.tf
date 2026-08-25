variable "name_prefix" {
  description = "Naming prefix."
  type        = string
}

variable "aws_region" {
  description = "AWS region (for dashboard widget queries)."
  type        = string
}

variable "log_retention_days" {
  description = "CloudWatch Logs retention (days) for the Lambda log group."
  type        = number
  default     = 30
}

variable "kms_key_arn" {
  description = "KMS key ARN used to encrypt the Lambda log group."
  type        = string
}

variable "lambda_function_name" {
  description = "Name of the stream-processor Lambda function to monitor."
  type        = string
}

variable "kinesis_stream_name" {
  description = "Name of the Kinesis stream to monitor."
  type        = string
}

variable "dynamodb_table_name" {
  description = "Name of the DynamoDB table to monitor."
  type        = string
}

variable "sns_topic_arn" {
  description = "SNS topic ARN to notify on alarm state changes."
  type        = string
}

variable "rds_enabled" {
  description = "Whether RDS is deployed (controls whether RDS alarms/widgets are created)."
  type        = bool
  default     = true
}

variable "rds_instance_id" {
  description = "RDS instance identifier to monitor (empty string if rds_enabled = false)."
  type        = string
  default     = ""
}

variable "compute_enabled" {
  description = "Whether the compute tier is deployed (controls whether ALB/ASG alarms/widgets are created)."
  type        = bool
  default     = true
}

variable "alb_arn_suffix" {
  description = "ARN suffix of the ALB (for CloudWatch metrics dimension). Empty string if compute_enabled = false."
  type        = string
  default     = ""
}

variable "asg_name" {
  description = "Auto Scaling Group name to monitor. Empty string if compute_enabled = false."
  type        = string
  default     = ""
}

variable "lambda_error_alarm_threshold" {
  description = "Number of Lambda errors within the evaluation period that triggers an alarm."
  type        = number
  default     = 5
}

variable "kinesis_iterator_age_threshold_ms" {
  description = "Kinesis GetRecords.IteratorAgeMilliseconds threshold (ms) that triggers an alarm (consumer lag)."
  type        = number
  default     = 60000
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
  default     = {}
}
