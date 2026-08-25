variable "name_prefix" {
  description = "Naming prefix."
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key ARN used to encrypt CloudTrail logs."
  type        = string
}

variable "log_retention_days" {
  description = "CloudWatch Logs retention (days) for the CloudTrail -> CloudWatch Logs integration."
  type        = number
  default     = 90
}

variable "enabled" {
  description = "Whether to enable CloudTrail."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
  default     = {}
}
