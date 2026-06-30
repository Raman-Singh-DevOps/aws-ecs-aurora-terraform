###############################################################################
# ElastiCache (Redis) — a single replication group running in cluster mode.
###############################################################################

resource "aws_elasticache_subnet_group" "this" {
  name        = var.subnet_group_name
  description = var.subnet_group_description
  subnet_ids  = var.subnet_ids
}

resource "aws_elasticache_parameter_group" "this" {
  name        = "${var.replication_group_id}-params"
  family      = var.parameter_group_family
  description = "Parameter group for ${var.replication_group_id}"

  # Cluster mode (sharding) must be enabled at the parameter-group level.
  parameter {
    name  = "cluster-enabled"
    value = "yes"
  }
}

resource "aws_elasticache_replication_group" "this" {
  replication_group_id = var.replication_group_id
  description          = var.replication_group_description

  engine               = "redis"
  engine_version       = var.engine_version
  node_type            = var.node_type
  port                 = var.port
  parameter_group_name = aws_elasticache_parameter_group.this.name
  subnet_group_name    = aws_elasticache_subnet_group.this.name
  security_group_ids   = [var.security_group_id]

  # Sharded Redis: num_node_groups shards, each with N read replicas.
  num_node_groups            = var.num_node_groups
  replicas_per_node_group    = var.replicas_per_node_group
  automatic_failover_enabled = true
  apply_immediately          = true
}
