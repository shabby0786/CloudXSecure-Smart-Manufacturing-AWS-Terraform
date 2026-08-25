output "glue_database_name" {
  description = "Name of the Glue Data Catalog database (empty string if disabled)."
  value       = var.enabled ? aws_glue_catalog_database.data_lake[0].name : ""
}

output "glue_crawler_name" {
  description = "Name of the Glue crawler (empty string if disabled)."
  value       = var.enabled ? aws_glue_crawler.processed_telemetry[0].name : ""
}

output "athena_workgroup_name" {
  description = "Name of the Athena workgroup (empty string if disabled)."
  value       = var.enabled ? aws_athena_workgroup.this[0].name : ""
}
