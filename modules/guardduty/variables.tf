variable "name_prefix" {
  description = "Naming prefix (used for the EventBridge rule/target names)."
  type        = string
}

variable "sns_topic_arn" {
  description = "SNS topic ARN to notify on GuardDuty findings."
  type        = string
}

variable "enabled" {
  description = "Whether to enable GuardDuty."
  type        = bool
  default     = true
}

variable "finding_publishing_frequency" {
  description = "How often GuardDuty exports findings (FIFTEEN_MINUTES, ONE_HOUR, SIX_HOURS)."
  type        = string
  default     = "FIFTEEN_MINUTES"
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
  default     = {}
}
