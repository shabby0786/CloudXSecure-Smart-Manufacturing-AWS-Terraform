variable "name_prefix" {
  description = "Naming prefix."
  type        = string
}

variable "sns_topic_arn" {
  description = "SNS topic ARN to notify on new Inspector findings."
  type        = string
}

variable "enabled" {
  description = "Whether to enable Amazon Inspector v2."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
  default     = {}
}
