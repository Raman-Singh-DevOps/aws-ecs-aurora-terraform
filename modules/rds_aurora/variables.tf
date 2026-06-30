variable "cluster_identifier" {
  description = "Identifier for the Aurora cluster."
  type        = string
}

variable "db_instance_count" {
  description = "Number of instances in the Aurora cluster."
  type        = number
}

variable "instance_class" {
  description = "Instance class for the Aurora instances (e.g. db.r5.large)."
  type        = string
}

variable "database_name" {
  description = "Name of the initial database to create."
  type        = string
}

variable "master_username" {
  description = "Master username for the cluster."
  type        = string
}

variable "master_password" {
  description = "Master password for the cluster. Provide via a secret, never hardcode."
  type        = string
  sensitive   = true
}

variable "engine" {
  description = "Aurora engine type (e.g. aurora-mysql)."
  type        = string
}

variable "engine_version" {
  description = "Aurora engine version."
  type        = string
}

variable "availability_zones" {
  description = "Availability zones for the cluster."
  type        = list(string)
}

variable "db_subnet_group_name" {
  description = "Name of the DB subnet group (created by the networking module)."
  type        = string
}

variable "rds_sg_id" {
  description = "ID of the RDS security group."
  type        = string
}
