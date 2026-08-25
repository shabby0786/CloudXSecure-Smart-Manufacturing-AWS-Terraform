variable "name_prefix" {
  description = "Naming prefix."
  type        = string
}

variable "execution_role_arn" {
  description = "ARN of the IAM role the Lambda function assumes."
  type        = string
}

variable "runtime" {
  description = "Lambda runtime."
  type        = string
  default     = "python3.12"
}

variable "memory_size" {
  description = "Memory size (MB)."
  type        = number
  default     = 256
}

variable "timeout" {
  description = "Timeout (seconds)."
  type        = number
  default     = 60
}

variable "kms_key_arn" {
  description = "KMS key ARN used to encrypt Lambda environment variables."
  type        = string
}

variable "kinesis_stream_arn" {
  description = "ARN of the Kinesis stream that triggers this Lambda."
  type        = string
}

variable "s3_data_lake_bucket_name" {
  description = "S3 data lake bucket name for processed output."
  type        = string
}

variable "dynamodb_table_name" {
  description = "DynamoDB table name for machine metrics."
  type        = string
}

variable "sns_topic_arn" {
  description = "SNS topic ARN for failure/threshold alerts."
  type        = string
}

variable "log_group_name" {
  description = "Name of the pre-created CloudWatch Log Group this function logs to."
  type        = string
}

variable "subnet_ids" {
  description = "Private application subnet IDs to deploy the Lambda ENIs into."
  type        = list(string)
}

variable "security_group_ids" {
  description = "Security group IDs attached to the Lambda ENIs."
  type        = list(string)
}

variable "environment" {
  description = "Deployment environment name, passed to the function as an env var."
  type        = string
}

variable "batch_size" {
  description = "Max number of Kinesis records to send to the Lambda per invocation."
  type        = number
  default     = 100
}

variable "starting_position" {
  description = "Kinesis event source mapping starting position."
  type        = string
  default     = "LATEST"
}

variable "temperature_alert_threshold_celsius" {
  description = "Machine temperature (Celsius) at or above which the function publishes an SNS alert."
  type        = number
  default     = 90
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
  default     = {}
}
