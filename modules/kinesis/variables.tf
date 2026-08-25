variable "name_prefix" {
  description = "Naming prefix."
  type        = string
}

variable "shard_count" {
  description = "Number of shards."
  type        = number
  default     = 1
}

variable "retention_hours" {
  description = "Data retention period (hours)."
  type        = number
  default     = 24
}

variable "kms_key_arn" {
  description = "KMS key ARN used for server-side encryption."
  type        = string
}

variable "enable_firehose" {
  description = "Whether to deploy a Firehose delivery stream archiving raw records to S3."
  type        = bool
  default     = true
}

variable "firehose_role_arn" {
  description = "ARN of the IAM role Firehose assumes. Required if enable_firehose = true."
  type        = string
  default     = ""
}

variable "s3_data_lake_bucket_arn" {
  description = "ARN of the S3 data lake bucket Firehose delivers raw records to. Required if enable_firehose = true."
  type        = string
  default     = ""
}

variable "firehose_buffer_interval_seconds" {
  description = "Firehose buffering interval before flushing to S3 (seconds)."
  type        = number
  default     = 300
}

variable "firehose_buffer_size_mb" {
  description = "Firehose buffering size before flushing to S3 (MB)."
  type        = number
  default     = 5
}

variable "log_retention_days" {
  description = "CloudWatch Logs retention (days) for the Firehose delivery log group."
  type        = number
  default     = 30
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
  default     = {}
}
