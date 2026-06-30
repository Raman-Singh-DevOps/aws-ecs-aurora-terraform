output "ecs_cluster_id" {
  description = "ID of the ECS cluster."
  value       = aws_ecs_cluster.this.id
}

output "task_definition_arns" {
  description = "ARNs of the ECS task definitions."
  value       = aws_ecs_task_definition.this[*].arn
}

output "service_ids" {
  description = "IDs of the ECS services."
  value       = aws_ecs_service.this[*].id
}

output "ecr_repository_urls" {
  description = "URLs of the created ECR repositories."
  value       = aws_ecr_repository.this[*].repository_url
}

output "task_execution_role_arn" {
  description = "ARN of the ECS task execution role."
  value       = aws_iam_role.task_execution.arn
}

output "task_role_arn" {
  description = "ARN of the ECS task role."
  value       = aws_iam_role.task.arn
}
