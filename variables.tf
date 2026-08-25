# =====================================================================
# variables.tf (root)
# =====================================================================

# ---------------------------------------------------------------------
# Naming / Tagging
# ---------------------------------------------------------------------

variable "project_name" {
  description = "Short project name used as a prefix for all resource names. Kept short deliberately: some AWS resources (ALB, target groups) cap names at 32 characters, and this prefix combines with environment + resource suffixes."
  type        = string
  default     = "cloudxsec"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,13}$", var.project_name))
    error_message = "project_name must be 3-14 lowercase alphanumeric/hyphen characters and start with a letter."
  }
}

variable "environment" {
  description = "Deployment environment name (dev, staging, prod)."
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "ap-south-1"
}

variable "tags" {
  description = "Additional tags merged into every resource."
  type        = map(string)
  default     = {}
}

# ---------------------------------------------------------------------
# Networking
# ---------------------------------------------------------------------

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.40.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block."
  }
}

variable "availability_zones" {
  description = "Availability zones to spread subnets across (2 required)."
  type        = list(string)
  default     = ["ap-south-1a", "ap-south-1b"]

  validation {
    condition     = length(var.availability_zones) == 2
    error_message = "Exactly 2 availability zones are required."
  }
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for the public subnets (NAT Gateway, ALB)."
  type        = list(string)
  default     = ["10.40.0.0/24", "10.40.1.0/24"]
}

variable "app_subnet_cidrs" {
  description = "CIDR blocks for the private application subnets (EC2/ASG, Lambda ENIs)."
  type        = list(string)
  default     = ["10.40.10.0/24", "10.40.11.0/24"]
}

variable "db_subnet_cidrs" {
  description = "CIDR blocks for the private database subnets (RDS)."
  type        = list(string)
  default     = ["10.40.20.0/24", "10.40.21.0/24"]
}

variable "single_nat_gateway" {
  description = "If true, deploy a single shared NAT Gateway (cost saving, dev/staging). If false, one NAT per AZ (prod, HA)."
  type        = bool
  default     = true
}

variable "enable_flow_logs" {
  description = "Whether to enable VPC Flow Logs to CloudWatch Logs."
  type        = bool
  default     = true
}

# ---------------------------------------------------------------------
# IoT
# ---------------------------------------------------------------------

variable "iot_topic_filter" {
  description = "MQTT topic filter the IoT rule subscribes to (e.g. all machine telemetry)."
  type        = string
  default     = "manufacturing/+/telemetry"
}

# ---------------------------------------------------------------------
# Kinesis / Streaming
# ---------------------------------------------------------------------

variable "kinesis_shard_count" {
  description = "Number of shards for the Kinesis Data Stream."
  type        = number
  default     = 1

  validation {
    condition     = var.kinesis_shard_count >= 1 && var.kinesis_shard_count <= 50
    error_message = "kinesis_shard_count must be between 1 and 50."
  }
}

variable "kinesis_retention_hours" {
  description = "Kinesis stream data retention period, in hours."
  type        = number
  default     = 24
}

variable "enable_firehose" {
  description = "Whether to deploy a Kinesis Firehose delivery stream that continuously archives raw telemetry to the S3 data lake (in addition to the Lambda stream processor)."
  type        = bool
  default     = true
}

variable "firehose_buffer_interval_seconds" {
  description = "Firehose buffering interval before flushing to S3 (seconds)."
  type        = number
  default     = 300
}

variable "firehose_buffer_size_mb" {
  description = "Firehose buffering size before flushing to S3 (MB)."
  type        = number
  default     = 5
}

# ---------------------------------------------------------------------
# Lambda (stream processor)
# ---------------------------------------------------------------------

variable "lambda_runtime" {
  description = "Lambda runtime for the stream processor."
  type        = string
  default     = "python3.12"
}

variable "lambda_memory_size" {
  description = "Lambda memory size (MB)."
  type        = number
  default     = 256
}

variable "lambda_timeout" {
  description = "Lambda timeout (seconds)."
  type        = number
  default     = 60
}

variable "lambda_batch_size" {
  description = "Max number of Kinesis records per Lambda invocation."
  type        = number
  default     = 100
}

# ---------------------------------------------------------------------
# S3 Data Lake
# ---------------------------------------------------------------------

variable "s3_glacier_transition_days" {
  description = "Days after object creation before transitioning to Glacier."
  type        = number
  default     = 90
}

variable "s3_expiration_days" {
  description = "Days after which data-lake objects are permanently deleted (0 disables expiration)."
  type        = number
  default     = 0
}

# ---------------------------------------------------------------------
# DynamoDB
# ---------------------------------------------------------------------

variable "dynamodb_billing_mode" {
  description = "DynamoDB billing mode: PAY_PER_REQUEST or PROVISIONED."
  type        = string
  default     = "PAY_PER_REQUEST"

  validation {
    condition     = contains(["PAY_PER_REQUEST", "PROVISIONED"], var.dynamodb_billing_mode)
    error_message = "dynamodb_billing_mode must be PAY_PER_REQUEST or PROVISIONED."
  }
}

variable "dynamodb_read_capacity" {
  description = "Read capacity units (PROVISIONED mode only)."
  type        = number
  default     = 5
}

variable "dynamodb_write_capacity" {
  description = "Write capacity units (PROVISIONED mode only)."
  type        = number
  default     = 5
}

# ---------------------------------------------------------------------
# RDS (cost-controlled: optional)
# ---------------------------------------------------------------------

variable "enable_rds" {
  description = "Whether to deploy the RDS database (MES/ERP-style relational store). Disable for a lean, low-cost dev environment."
  type        = bool
  default     = true
}

variable "rds_engine" {
  description = "RDS engine."
  type        = string
  default     = "postgres"
}

variable "rds_engine_version" {
  description = "RDS engine version."
  type        = string
  default     = "16.4"
}

variable "rds_instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t4g.micro"
}

variable "rds_allocated_storage" {
  description = "RDS allocated storage (GB)."
  type        = number
  default     = 20
}

variable "rds_multi_az" {
  description = "Whether to deploy RDS Multi-AZ (HA, prod)."
  type        = bool
  default     = false
}

variable "rds_backup_retention_days" {
  description = "RDS automated backup retention period (days)."
  type        = number
  default     = 7
}

variable "rds_master_username" {
  description = "RDS master username."
  type        = string
  default     = "cxsadmin"
}

# ---------------------------------------------------------------------
# Compute (EC2 + Auto Scaling Group + ALB, cost-controlled: optional)
# ---------------------------------------------------------------------

variable "enable_compute" {
  description = "Whether to deploy the application compute tier (ALB + Auto Scaling Group of EC2 instances). Disable for a data/security-services-only deployment."
  type        = bool
  default     = true
}

variable "compute_instance_type" {
  description = "EC2 instance type for the application tier."
  type        = string
  default     = "t3.micro"
}

variable "compute_min_size" {
  description = "Auto Scaling Group minimum size."
  type        = number
  default     = 1
}

variable "compute_max_size" {
  description = "Auto Scaling Group maximum size."
  type        = number
  default     = 3
}

variable "compute_desired_capacity" {
  description = "Auto Scaling Group desired capacity."
  type        = number
  default     = 2
}

# ---------------------------------------------------------------------
# Analytics (Glue + Athena)
# ---------------------------------------------------------------------

variable "enable_analytics" {
  description = "Whether to deploy the Glue Data Catalog + Athena workgroup over the S3 data lake."
  type        = bool
  default     = true
}

# ---------------------------------------------------------------------
# Monitoring / Notifications
# ---------------------------------------------------------------------

variable "alert_email_addresses" {
  description = "Email addresses to subscribe to the SNS alert topic."
  type        = list(string)
  default     = []
}

variable "log_retention_days" {
  description = "Default CloudWatch Logs retention period (days)."
  type        = number
  default     = 30
}

variable "lambda_error_alarm_threshold" {
  description = "Number of stream-processor Lambda errors within the evaluation period that triggers an alarm."
  type        = number
  default     = 5
}

variable "kinesis_iterator_age_threshold_ms" {
  description = "Kinesis GetRecords.IteratorAgeMilliseconds threshold (ms) that triggers an alarm (consumer lag)."
  type        = number
  default     = 60000
}

# ---------------------------------------------------------------------
# Security toggles (cost + blast-radius control)
# ---------------------------------------------------------------------

variable "enable_waf" {
  description = "Whether to attach AWS WAF (managed rule groups) to the Application Load Balancer."
  type        = bool
  default     = true
}

variable "enable_guardduty" {
  description = "Whether to enable Amazon GuardDuty threat detection."
  type        = bool
  default     = true
}

variable "enable_security_hub" {
  description = "Whether to enable AWS Security Hub + the AWS Foundational Security Best Practices standard."
  type        = bool
  default     = true
}

variable "enable_inspector" {
  description = "Whether to enable Amazon Inspector v2 (EC2 + ECR vulnerability scanning)."
  type        = bool
  default     = true
}

variable "enable_config" {
  description = "Whether to enable AWS Config (configuration compliance recording)."
  type        = bool
  default     = true
}

variable "enable_cloudtrail" {
  description = "Whether to enable AWS CloudTrail (API audit logging). Left on by default even in dev - disabling this defeats the project's auditability goals."
  type        = bool
  default     = true
}

variable "kms_deletion_window_days" {
  description = "Waiting period (days) before a KMS key is deleted after destroy."
  type        = number
  default     = 30
}

# ---------------------------------------------------------------------
# Backup / DR (cost-controlled: optional)
# ---------------------------------------------------------------------

variable "enable_backup" {
  description = "Whether to enable AWS Backup for RDS + DynamoDB."
  type        = bool
  default     = true
}

variable "backup_retention_days" {
  description = "AWS Backup retention period (days)."
  type        = number
  default     = 35
}

variable "backup_schedule_cron" {
  description = "AWS Backup plan schedule, in AWS cron syntax (UTC)."
  type        = string
  default     = "cron(0 18 * * ? *)" # 18:00 UTC daily
}
