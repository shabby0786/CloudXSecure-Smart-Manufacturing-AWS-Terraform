project_name = "cloudxsec"
environment  = "staging"
aws_region   = "ap-south-1"

vpc_cidr            = "10.41.0.0/16"
availability_zones  = ["ap-south-1a", "ap-south-1b"]
public_subnet_cidrs = ["10.41.0.0/24", "10.41.1.0/24"]
app_subnet_cidrs    = ["10.41.10.0/24", "10.41.11.0/24"]
db_subnet_cidrs     = ["10.41.20.0/24", "10.41.21.0/24"]
single_nat_gateway  = true
enable_flow_logs    = true

iot_topic_filter = "manufacturing/+/telemetry"

kinesis_shard_count              = 2
kinesis_retention_hours          = 48
enable_firehose                  = true
firehose_buffer_interval_seconds = 300
firehose_buffer_size_mb          = 5

lambda_runtime     = "python3.12"
lambda_memory_size = 256
lambda_timeout     = 60
lambda_batch_size  = 100

s3_glacier_transition_days = 60
s3_expiration_days         = 0

dynamodb_billing_mode = "PAY_PER_REQUEST"

enable_rds                = true
rds_engine                = "postgres"
rds_engine_version        = "16.4"
rds_instance_class        = "db.t4g.small"
rds_allocated_storage     = 50
rds_multi_az              = false
rds_backup_retention_days = 7
rds_master_username       = "cxsadmin"

enable_compute           = true
compute_instance_type    = "t3.small"
compute_min_size         = 2
compute_max_size         = 4
compute_desired_capacity = 2

enable_analytics = true

alert_email_addresses = []
log_retention_days    = 30

enable_waf               = true
enable_guardduty         = true
enable_security_hub      = true
enable_inspector         = true
enable_config            = true
enable_cloudtrail        = true
kms_deletion_window_days = 14

enable_backup         = true
backup_retention_days = 30
backup_schedule_cron  = "cron(0 18 * * ? *)"

lambda_error_alarm_threshold      = 5
kinesis_iterator_age_threshold_ms = 60000

tags = {
  CostCenter = "engineering-staging"
}
