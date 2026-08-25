output "detector_id" {
  description = "ID of the GuardDuty detector (empty string if disabled)."
  value       = var.enabled ? aws_guardduty_detector.this[0].id : ""
}
