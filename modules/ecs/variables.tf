variable "cluster_name" {
  description = "Name of the ECS cluster."
  type        = string
}

variable "repository_count" {
  description = "Number of ECR repositories to create."
  type        = number
}

variable "repository_name_prefix" {
  description = "Prefix for ECR repository names."
  type        = string
}

variable "task_definition_count" {
  description = "Number of ECS task definitions to create."
  type        = number
}

variable "task_definition_family" {
  description = "Family name prefix for ECS task definitions."
  type        = string
}

variable "cpu" {
  description = "CPU units for the ECS task."
  type        = string
}

variable "memory" {
  description = "Memory (MiB) for the ECS task."
  type        = string
}

variable "container_port" {
  description = "Container port exposed by the task."
  type        = number
}

variable "host_port" {
  description = "Host port (matches container_port for awsvpc/Fargate)."
  type        = number
}

variable "protocol" {
  description = "Protocol for the container port mapping."
  type        = string
}

variable "network_mode" {
  description = "Network mode for ECS tasks (awsvpc for Fargate)."
  type        = string
}

variable "requires_compatibilities" {
  description = "Launch type compatibility for the task definition (e.g. FARGATE)."
  type        = string
}

variable "service_count" {
  description = "Number of ECS services to create."
  type        = number
}

variable "service_name_prefix" {
  description = "Prefix for ECS service names."
  type        = string
}

variable "service_desired_count" {
  description = "Desired number of running tasks per service."
  type        = number
}

variable "private_subnet_ids" {
  description = "Private subnet IDs the tasks run in."
  type        = list(string)
}

variable "ecs_security_group_id" {
  description = "Security group ID applied to the tasks."
  type        = string
}

variable "target_group_arns" {
  description = "ALB target group ARNs (one per service) the tasks register with."
  type        = list(string)
}

variable "aws_region" {
  description = "AWS region, used for the awslogs driver."
  type        = string
}

variable "log_group_name" {
  description = "CloudWatch log group the awslogs driver writes to."
  type        = string
}
