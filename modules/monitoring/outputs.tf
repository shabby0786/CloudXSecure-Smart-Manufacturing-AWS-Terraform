output "log_group_name" {
  description = "Name of the Lambda CloudWatch Log Group."
  value       = aws_cloudwatch_log_group.lambda.name
}

output "log_group_arn" {
  description = "ARN of the Lambda CloudWatch Log Group."
  value       = aws_cloudwatch_log_group.lambda.arn
}

output "dashboard_name" {
  description = "Name of the CloudWatch dashboard."
  value       = aws_cloudwatch_dashboard.this.dashboard_name
}
