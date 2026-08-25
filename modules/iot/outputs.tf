output "device_policy_name" {
  description = "Name of the IoT device policy (attach this to device certificates)."
  value       = aws_iot_policy.device.name
}

output "iot_rule_name" {
  description = "Name of the IoT topic rule forwarding telemetry to Kinesis."
  value       = aws_iot_topic_rule.telemetry_to_kinesis.name
}

output "iot_endpoint_note" {
  description = "Reminder of how to retrieve the account's IoT data endpoint (not a Terraform-managed value)."
  value       = "Run: aws iot describe-endpoint --endpoint-type iot:Data-ATS"
}
