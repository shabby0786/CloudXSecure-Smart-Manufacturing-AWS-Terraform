variable "name_prefix" {
  description = "Naming prefix."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID the security groups belong to."
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR block, used to scope internal-only ingress rules."
  type        = string
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
  default     = {}
}
