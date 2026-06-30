output "replication_group_id" {
  description = "ID of the Redis replication group."
  value       = aws_elasticache_replication_group.this.id
}

output "configuration_endpoint_address" {
  description = "Configuration endpoint address (cluster mode enabled)."
  value       = aws_elasticache_replication_group.this.configuration_endpoint_address
}
