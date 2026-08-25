variable "name_prefix" {
  description = "Naming prefix."
  type        = string
}

variable "billing_mode" {
  description = "DynamoDB billing mode: PAY_PER_REQUEST or PROVISIONED."
  type        = string
  default     = "PAY_PER_REQUEST"
}

variable "read_capacity" {
  description = "Read capacity units (PROVISIONED mode only)."
  type        = number
  default     = 5
}

variable "write_capacity" {
  description = "Write capacity units (PROVISIONED mode only)."
  type        = number
  default     = 5
}

variable "kms_key_arn" {
  description = "KMS key ARN used for encryption at rest."
  type        = string
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
  default     = {}
}
