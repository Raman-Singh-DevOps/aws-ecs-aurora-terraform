output "log_group_name" {
  description = "Name of the CloudWatch log group."
  value       = aws_cloudwatch_log_group.this.name
}

output "log_group_arn" {
  description = "ARN of the CloudWatch log group."
  value       = aws_cloudwatch_log_group.this.arn
}

output "retention_in_days" {
  description = "Retention period (days) for the log group."
  value       = aws_cloudwatch_log_group.this.retention_in_days
}
