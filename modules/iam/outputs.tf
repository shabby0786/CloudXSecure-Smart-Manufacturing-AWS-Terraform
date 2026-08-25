output "lambda_stream_processor_role_arn" {
  description = "ARN of the Lambda stream-processor execution role."
  value       = aws_iam_role.lambda_stream_processor.arn
}

output "ec2_app_instance_profile_name" {
  description = "Name of the EC2 application-tier instance profile."
  value       = aws_iam_instance_profile.ec2_app.name
}

output "ec2_app_role_arn" {
  description = "ARN of the EC2 application-tier role."
  value       = aws_iam_role.ec2_app.arn
}

output "firehose_role_arn" {
  description = "ARN of the Kinesis Firehose role."
  value       = aws_iam_role.firehose.arn
}

output "iot_rule_role_arn" {
  description = "ARN of the IoT Core rule role."
  value       = aws_iam_role.iot_rule.arn
}
