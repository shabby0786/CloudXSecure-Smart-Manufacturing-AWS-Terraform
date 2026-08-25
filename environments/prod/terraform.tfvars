project_name = "cloudxsec"
environment  = "prod"
aws_region   = "ap-south-1"

vpc_cidr            = "10.42.0.0/16"
availability_zones  = ["ap-south-1a", "ap-south-1b"]
public_subnet_cidrs = ["10.42.0.0/24", "10.42.1.0/24"]
app_subnet_cidrs    = ["10.42.10.0/24", "10.42.11.0/24"]
db_subnet_cidrs     = ["10.42.20.0/24", "10.42.21.0/24"]
single_nat_gateway  = false # one NAT Gateway per AZ for high availability
enable_flow_logs    = true

iot_topic_filter = "manufacturing/+/telemetry"

kinesis_shard_count              = 4
kinesis_retention_hours          = 168 # 7 days
enable_firehose                  = true
firehose_buffer_interval_seconds = 60
firehose_buffer_size_mb          = 5

lambda_runtime     = "python3.12"
lambda_memory_size = 512
lambda_timeout     = 90
lambda_batch_size  = 100

s3_glacier_transition_days = 90
s3_expiration_days         = 0

dynamodb_billing_mode = "PAY_PER_REQUEST"

enable_rds                = true
rds_engine                = "postgres"
rds_engine_version        = "16.4"
rds_instance_class        = "db.t4g.medium"
rds_allocated_storage     = 100
rds_multi_az              = true
rds_backup_retention_days = 30
rds_master_username       = "cxsadmin"

enable_compute           = true
compute_instance_type    = "t3.medium"
compute_min_size         = 2
compute_max_size         = 6
compute_desired_capacity = 3

enable_analytics = true

alert_email_addresses = ["soc-oncall@example.com"]
log_retention_days    = 90

enable_waf               = true
enable_guardduty         = true
enable_security_hub      = true
enable_inspector         = true
enable_config            = true
enable_cloudtrail        = true
kms_deletion_window_days = 30

enable_backup         = true
backup_retention_days = 90
backup_schedule_cron  = "cron(0 18 * * ? *)"

lambda_error_alarm_threshold      = 10
kinesis_iterator_age_threshold_ms = 30000

tags = {
  CostCenter = "engineering-prod"
}
