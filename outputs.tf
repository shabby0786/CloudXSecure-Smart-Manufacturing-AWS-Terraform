# =====================================================================
# outputs.tf (root)
# =====================================================================

output "vpc_id" {
  description = "ID of the VPC."
  value       = module.vpc.vpc_id
}

output "app_subnet_ids" {
  description = "IDs of the private application subnets."
  value       = module.vpc.app_subnet_ids
}

output "db_subnet_ids" {
  description = "IDs of the private database subnets."
  value       = module.vpc.db_subnet_ids
}

output "kinesis_stream_name" {
  description = "Name of the Kinesis Data Stream."
  value       = module.kinesis.stream_name
}

output "iot_device_policy_name" {
  description = "Name of the IoT device policy (attach this to device certificates)."
  value       = module.iot.device_policy_name
}

output "s3_data_lake_bucket_name" {
  description = "Name of the S3 data lake bucket."
  value       = module.s3_data_lake.bucket_name
}

output "dynamodb_table_name" {
  description = "Name of the DynamoDB machine-metrics table."
  value       = module.dynamodb.table_name
}

output "rds_endpoint" {
  description = "RDS connection endpoint (empty string if RDS is disabled)."
  value       = module.rds.db_endpoint
}

output "rds_master_user_secret_arn" {
  description = "ARN of the Secrets Manager secret holding the RDS master credential (empty string if RDS is disabled)."
  value       = module.rds.master_user_secret_arn
}

output "glue_database_name" {
  description = "Name of the Glue Data Catalog database (empty string if analytics is disabled)."
  value       = module.glue_athena.glue_database_name
}

output "athena_workgroup_name" {
  description = "Name of the Athena workgroup (empty string if analytics is disabled)."
  value       = module.glue_athena.athena_workgroup_name
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer (empty string if compute is disabled)."
  value       = module.compute.alb_dns_name
}

output "dashboard_name" {
  description = "Name of the CloudWatch dashboard."
  value       = module.monitoring.dashboard_name
}

output "sns_topic_arn" {
  description = "ARN of the SNS alert topic."
  value       = module.sns.topic_arn
}

output "kms_key_arn" {
  description = "ARN of the KMS key used across the project."
  value       = module.kms.key_arn
}

output "cloudtrail_bucket_name" {
  description = "Name of the CloudTrail S3 bucket (empty string if disabled)."
  value       = module.cloudtrail.trail_bucket_name
}

output "backup_vault_name" {
  description = "Name of the AWS Backup vault (empty string if disabled)."
  value       = module.backup.vault_name
}
