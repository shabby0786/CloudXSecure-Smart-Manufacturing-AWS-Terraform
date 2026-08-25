output "vault_name" {
  description = "Name of the AWS Backup vault (empty string if disabled)."
  value       = var.enabled ? aws_backup_vault.this[0].name : ""
}

output "plan_id" {
  description = "ID of the AWS Backup plan (empty string if disabled)."
  value       = var.enabled ? aws_backup_plan.this[0].id : ""
}
