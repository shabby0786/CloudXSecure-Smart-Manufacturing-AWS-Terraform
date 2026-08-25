output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer (empty string if disabled)."
  value       = var.enabled ? aws_lb.app[0].dns_name : ""
}

output "alb_arn" {
  description = "ARN of the Application Load Balancer (empty string if disabled)."
  value       = var.enabled ? aws_lb.app[0].arn : ""
}

output "alb_arn_suffix" {
  description = "ARN suffix of the ALB, required for CloudWatch metric dimensions (e.g. app/my-alb/1234567890abcdef) - the full ARN does NOT work as a CloudWatch dimension value (empty string if disabled)."
  value       = var.enabled ? aws_lb.app[0].arn_suffix : ""
}

output "asg_name" {
  description = "Name of the Auto Scaling Group (empty string if disabled)."
  value       = var.enabled ? aws_autoscaling_group.app[0].name : ""
}

output "waf_web_acl_arn" {
  description = "ARN of the WAF Web ACL (empty string if disabled)."
  value       = var.enabled && var.enable_waf ? aws_wafv2_web_acl.alb[0].arn : ""
}
