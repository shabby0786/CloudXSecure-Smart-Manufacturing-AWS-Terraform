variable "name_prefix" {
  description = "Naming prefix."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID."
  type        = string
}

variable "db_subnet_ids" {
  description = "Private database subnet IDs."
  type        = list(string)
}

variable "db_security_group_id" {
  description = "Security group ID controlling inbound access to RDS."
  type        = string
}

variable "engine" {
  description = "RDS engine."
  type        = string
  default     = "postgres"
}

variable "engine_version" {
  description = "RDS engine version."
  type        = string
  default     = "16.4"
}

variable "instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t4g.micro"
}

variable "allocated_storage" {
  description = "Allocated storage (GB)."
  type        = number
  default     = 20
}

variable "multi_az" {
  description = "Whether to deploy Multi-AZ."
  type        = bool
  default     = false
}

variable "backup_retention_days" {
  description = "Automated backup retention period (days)."
  type        = number
  default     = 7
}

variable "master_username" {
  description = "Master username."
  type        = string
  default     = "cxsadmin"
}

variable "database_name" {
  description = "Initial database name. PostgreSQL/RDS require this to start with a letter and contain only letters, digits, and underscores - NO hyphens (unlike almost every other name in this project). Pass a hyphen-free value (e.g. replace(local.name_prefix, \"-\", \"_\"))."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9_]*$", var.database_name))
    error_message = "database_name must start with a letter and contain only letters, digits, and underscores (no hyphens)."
  }
}

variable "kms_key_arn" {
  description = "KMS key ARN used for storage encryption."
  type        = string
}

variable "enabled" {
  description = "Whether to create the RDS instance at all."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
  default     = {}
}
