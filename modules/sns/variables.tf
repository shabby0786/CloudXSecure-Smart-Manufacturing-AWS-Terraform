variable "name_prefix" {
  description = "Naming prefix."
  type        = string
}

variable "alert_email_addresses" {
  description = "Email addresses to subscribe to the alert topic."
  type        = list(string)
  default     = []
}

variable "kms_key_arn" {
  description = "KMS key ARN used to encrypt the topic."
  type        = string
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
  default     = {}
}
