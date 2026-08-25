variable "name_prefix" {
  description = "Naming prefix."
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key ARN used to encrypt the backup vault."
  type        = string
}

variable "sns_topic_arn" {
  description = "SNS topic ARN for backup job status notifications."
  type        = string
}

variable "retention_days" {
  description = "Backup retention period (days)."
  type        = number
  default     = 35
}

variable "schedule_cron" {
  description = "AWS Backup plan schedule, in AWS cron syntax (UTC)."
  type        = string
  default     = "cron(0 18 * * ? *)"
}

variable "rds_instance_arn" {
  description = "ARN of the RDS instance to back up. Empty string if RDS is disabled."
  type        = string
  default     = ""
}

variable "dynamodb_table_arn" {
  description = "ARN of the DynamoDB table to back up."
  type        = string
}

variable "enabled" {
  description = "Whether to enable AWS Backup."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
  default     = {}
}
