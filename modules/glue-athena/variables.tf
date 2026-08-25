variable "name_prefix" {
  description = "Naming prefix."
  type        = string
}

variable "name_prefix_underscored" {
  description = "Hyphen-free version of name_prefix. Glue/Athena database and table names follow Hive naming conventions (lowercase letters, digits, underscores only) - hyphens are not safely usable without quoting every query."
  type        = string
}

variable "s3_data_lake_bucket_name" {
  description = "Name of the S3 data lake bucket to catalog."
  type        = string
}

variable "s3_data_lake_bucket_arn" {
  description = "ARN of the S3 data lake bucket to catalog."
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key ARN used to encrypt Athena query results."
  type        = string
}

variable "enabled" {
  description = "Whether to deploy the Glue Data Catalog + Athena workgroup."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
  default     = {}
}
