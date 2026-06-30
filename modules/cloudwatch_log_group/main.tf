###############################################################################
# CloudWatch log group used by the ECS tasks' awslogs driver.
###############################################################################

resource "aws_cloudwatch_log_group" "this" {
  name              = var.log_group_name
  retention_in_days = var.retention_days
}
