variable "log_group_name" {
  description = "Name of the CloudWatch log group."
  type        = string
}

variable "retention_days" {
  description = "Retention period (days) for the log group."
  type        = number
}
