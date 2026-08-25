variable "name_prefix" {
  description = "Naming prefix."
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key ARN used for SSE-KMS encryption."
  type        = string
}

variable "glacier_transition_days" {
  description = "Days after object creation before transitioning to Glacier."
  type        = number
  default     = 90
}

variable "expiration_days" {
  description = "Days after which objects are permanently deleted (0 disables expiration)."
  type        = number
  default     = 0
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
  default     = {}
}
