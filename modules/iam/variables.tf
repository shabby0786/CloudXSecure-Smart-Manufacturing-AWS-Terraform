variable "name_prefix" {
  description = "Naming prefix."
  type        = string
}

variable "kinesis_stream_arn" {
  description = "ARN of the Kinesis Data Stream (read access for Lambda, write access for IoT rule)."
  type        = string
}

variable "s3_data_lake_bucket_arn" {
  description = "ARN of the S3 data lake bucket."
  type        = string
}

variable "dynamodb_table_arn" {
  description = "ARN of the DynamoDB metrics table."
  type        = string
}

variable "sns_topic_arn" {
  description = "ARN of the SNS alert topic."
  type        = string
}

variable "kms_key_arn" {
  description = "ARN of the KMS key used across the project - notably here, to encrypt the Kinesis stream. A producer calling kinesis:PutRecord on an SSE-KMS stream also needs kms:GenerateDataKey on that key, distinct from the kinesis:PutRecord action itself, which the IoT rule role's policy grants explicitly."
  type        = string
}

variable "rds_master_user_secret_arn" {
  description = "ARN of the Secrets Manager secret holding the RDS master password (empty string if RDS is disabled)."
  type        = string
  default     = ""
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
  default     = {}
}
