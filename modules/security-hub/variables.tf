variable "name_prefix" {
  description = "Naming prefix."
  type        = string
}

variable "sns_topic_arn" {
  description = "SNS topic ARN to notify on new Security Hub findings."
  type        = string
}

variable "enabled" {
  description = "Whether to enable Security Hub."
  type        = bool
  default     = true
}

variable "guardduty_detector_id" {
  description = "GuardDuty detector ID, used to sequence Security Hub after GuardDuty (both write to the same finding aggregation layer; avoids a rare race on first enable). Empty string if GuardDuty is disabled."
  type        = string
  default     = ""
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
  default     = {}
}
