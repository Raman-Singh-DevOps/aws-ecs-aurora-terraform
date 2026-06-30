###############################################################################
# Networking
###############################################################################
output "vpc_id" {
  description = "ID of the VPC."
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets."
  value       = module.networking.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets."
  value       = module.networking.private_subnet_ids
}

output "nat_gateway_id" {
  description = "ID of the NAT gateway."
  value       = module.networking.nat_gateway_id
}

output "load_balancer_arn" {
  description = "ARN of the Application Load Balancer."
  value       = module.networking.load_balancer_arn
}

output "load_balancer_name" {
  description = "Name of the Application Load Balancer."
  value       = module.networking.load_balancer_name
}

###############################################################################
# ECS
###############################################################################
output "ecs_cluster_id" {
  description = "ID of the ECS cluster."
  value       = module.ecs.ecs_cluster_id
}

output "ecs_task_definition_arns" {
  description = "ARNs of the ECS task definitions."
  value       = module.ecs.task_definition_arns
}

output "ecs_service_ids" {
  description = "IDs of the ECS services."
  value       = module.ecs.service_ids
}

###############################################################################
# CloudWatch
###############################################################################
output "log_group_name" {
  description = "Name of the CloudWatch log group."
  value       = module.cloudwatch_log_group.log_group_name
}

output "log_group_arn" {
  description = "ARN of the CloudWatch log group."
  value       = module.cloudwatch_log_group.log_group_arn
}

###############################################################################
# WAF
###############################################################################
output "web_acl_arn" {
  description = "ARN of the WAFv2 WebACL."
  value       = module.waf.web_acl_arn
}

###############################################################################
# ElastiCache
###############################################################################
output "redis_configuration_endpoint" {
  description = "Configuration endpoint of the Redis (cluster mode) replication group."
  value       = module.elastic_cache.configuration_endpoint_address
}

###############################################################################
# RDS Aurora
###############################################################################
output "aurora_cluster_endpoint" {
  description = "Writer endpoint of the Aurora cluster."
  value       = module.rds_aurora.cluster_endpoint
}

output "aurora_reader_endpoint" {
  description = "Reader endpoint of the Aurora cluster."
  value       = module.rds_aurora.cluster_reader_endpoint
}
