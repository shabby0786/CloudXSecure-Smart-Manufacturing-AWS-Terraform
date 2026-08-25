variable "name_prefix" {
  description = "Naming prefix."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID."
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs for the ALB."
  type        = list(string)
}

variable "app_subnet_ids" {
  description = "Private application subnet IDs for the Auto Scaling Group."
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "Security group ID for the ALB."
  type        = string
}

variable "app_security_group_id" {
  description = "Security group ID for the application instances."
  type        = string
}

variable "instance_profile_name" {
  description = "IAM instance profile name for the application instances."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "min_size" {
  description = "Auto Scaling Group minimum size."
  type        = number
  default     = 1
}

variable "max_size" {
  description = "Auto Scaling Group maximum size."
  type        = number
  default     = 3
}

variable "desired_capacity" {
  description = "Auto Scaling Group desired capacity."
  type        = number
  default     = 2
}

variable "kms_key_arn" {
  description = "KMS key ARN used to encrypt EBS volumes."
  type        = string
}

variable "enable_waf" {
  description = "Whether to attach a WAF Web ACL to the ALB."
  type        = bool
  default     = true
}

variable "acm_certificate_arn" {
  description = "ARN of an ACM certificate for the HTTPS listener. Leave empty to deploy HTTP-only (fine for initial/demo deployment; issue a cert via ACM + Route 53 and set this before going to production)."
  type        = string
  default     = ""
}

variable "enabled" {
  description = "Whether to deploy the compute tier at all."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
  default     = {}
}
