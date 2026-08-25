variable "name_prefix" {
  description = "Naming prefix."
  type        = string
}

variable "deletion_window_in_days" {
  description = "Waiting period (days) before the KMS key is deleted after a destroy."
  type        = number
  default     = 30
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
  default     = {}
}
