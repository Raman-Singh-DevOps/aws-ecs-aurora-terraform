variable "subnet_group_name" {
  description = "Name of the ElastiCache subnet group."
  type        = string
}

variable "subnet_group_description" {
  description = "Description of the ElastiCache subnet group."
  type        = string
}

variable "subnet_ids" {
  description = "Private subnet IDs the Redis cluster runs in."
  type        = list(string)
}

variable "security_group_id" {
  description = "Security group ID applied to the Redis cluster."
  type        = string
}

variable "replication_group_id" {
  description = "Identifier for the replication group."
  type        = string
}

variable "replication_group_description" {
  description = "Description for the replication group."
  type        = string
}

variable "node_type" {
  description = "Node type for the Redis cluster (e.g. cache.t4g.micro)."
  type        = string
}

variable "engine_version" {
  description = "Redis engine version."
  type        = string
}

variable "port" {
  description = "Port the Redis cluster listens on."
  type        = number
  default     = 6379
}

variable "parameter_group_family" {
  description = "Parameter group family (must match the engine version, e.g. redis7)."
  type        = string
}

variable "num_node_groups" {
  description = "Number of shards (node groups)."
  type        = number
  default     = 1
}

variable "replicas_per_node_group" {
  description = "Number of read replicas per shard."
  type        = number
  default     = 1
}
