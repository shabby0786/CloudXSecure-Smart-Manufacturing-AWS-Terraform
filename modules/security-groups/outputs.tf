output "alb_sg_id" {
  description = "ID of the ALB security group."
  value       = aws_security_group.alb.id
}

output "app_sg_id" {
  description = "ID of the application-tier security group."
  value       = aws_security_group.app.id
}

output "lambda_sg_id" {
  description = "ID of the Lambda security group."
  value       = aws_security_group.lambda.id
}

output "db_sg_id" {
  description = "ID of the database security group."
  value       = aws_security_group.db.id
}
