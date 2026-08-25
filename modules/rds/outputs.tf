output "db_instance_id" {
  description = "RDS instance identifier (empty string if disabled)."
  value       = var.enabled ? aws_db_instance.this[0].id : ""
}

output "db_instance_arn" {
  description = "RDS instance ARN, required by AWS Backup selections (empty string if disabled)."
  value       = var.enabled ? aws_db_instance.this[0].arn : ""
}

output "db_endpoint" {
  description = "RDS connection endpoint (host:port) (empty string if disabled)."
  value       = var.enabled ? aws_db_instance.this[0].endpoint : ""
}

output "db_address" {
  description = "RDS hostname without the port (empty string if disabled)."
  value       = var.enabled ? aws_db_instance.this[0].address : ""
}

output "master_user_secret_arn" {
  description = "ARN of the Secrets Manager secret holding the auto-managed master credential (empty string if disabled)."
  value       = var.enabled ? aws_db_instance.this[0].master_user_secret[0].secret_arn : ""
}
