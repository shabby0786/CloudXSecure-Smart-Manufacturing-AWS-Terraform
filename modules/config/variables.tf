variable "name_prefix" {
  description = "Naming prefix."
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key ARN used to encrypt the Config S3 bucket."
  type        = string
}

variable "sns_topic_arn" {
  description = "SNS topic ARN for Config compliance change notifications."
  type        = string
}

variable "enabled" {
  description = "Whether to enable AWS Config."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
  default     = {}
}
