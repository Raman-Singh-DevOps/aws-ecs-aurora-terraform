###############################################################################
# Global
###############################################################################
variable "aws_region" {
  description = "AWS region to deploy the stack into. Must contain the AZs listed in availability_zones."
  type        = string
  default     = "eu-west-1"
}

###############################################################################
# Networking
###############################################################################
variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "vpc_name" {
  description = "Name tag for the VPC."
  type        = string
  default     = "platform-vpc"
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for the public subnets (one per AZ)."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "public_subnet_name" {
  description = "Name prefix for the public subnets."
  type        = string
  default     = "public-subnet"
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for the private subnets (one per AZ)."
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.11.0/24"]
}

variable "private_subnet_name" {
  description = "Name prefix for the private subnets."
  type        = string
  default     = "private-subnet"
}

variable "availability_zones" {
  description = "Availability zones to spread the subnets across. Length must match the subnet CIDR lists."
  type        = list(string)
  default     = ["eu-west-1a", "eu-west-1b"]
}

variable "public_route_table_name" {
  description = "Name tag for the public route table."
  type        = string
  default     = "public-route-table"
}

variable "private_route_table_name" {
  description = "Name tag for the private route table."
  type        = string
  default     = "private-route-table"
}

variable "internet_gateway_name" {
  description = "Name tag for the internet gateway."
  type        = string
  default     = "platform-igw"
}

variable "elastic_ip_name" {
  description = "Name tag for the NAT gateway's Elastic IP."
  type        = string
  default     = "platform-eip"
}

variable "nat_gateway_name" {
  description = "Name tag for the NAT gateway."
  type        = string
  default     = "platform-nat"
}

# --- ECS security group ---
variable "ecs_security_group_name" {
  description = "Name of the ECS security group."
  type        = string
}

variable "ecs_inbound_port" {
  description = "Inbound port for ECS (rule allows traffic from the load balancer SG)."
  type        = number
}

variable "ecs_outbound_port" {
  description = "Outbound port for ECS (0 with protocol -1 means all)."
  type        = number
}

variable "ecs_outbound_cidr" {
  description = "CIDR block for outbound traffic from ECS."
  type        = string
}

# --- Load balancer security group ---
variable "load_balancer_sg_name" {
  description = "Name of the load balancer security group."
  type        = string
}

variable "load_balancer_inbound_port" {
  description = "Inbound ports for the load balancer (e.g. [80, 443])."
  type        = list(number)
}

variable "load_balancer_inbound_cidr" {
  description = "CIDR block for inbound traffic to the load balancer."
  type        = string
}

variable "load_balancer_outbound_port" {
  description = "Outbound port for the load balancer."
  type        = number
}

variable "load_balancer_outbound_cidr" {
  description = "CIDR block for outbound traffic from the load balancer."
  type        = string
}

variable "load_balancer_name" {
  description = "Name of the Application Load Balancer."
  type        = string
}

# --- RDS security group ---
variable "rds_sg_name" {
  description = "Name of the RDS security group."
  type        = string
}

variable "rds_inbound_port" {
  description = "Inbound port for RDS (e.g. 3306 for MySQL)."
  type        = number
}

variable "rds_outbound_port" {
  description = "Outbound port for RDS."
  type        = number
}

variable "rds_outbound_cidr" {
  description = "CIDR block for outbound traffic from RDS."
  type        = string
}

# --- ElastiCache security group ---
variable "elasticache_sg_name" {
  description = "Name of the ElastiCache security group."
  type        = string
}

variable "elasticache_inbound_port" {
  description = "Inbound port for ElastiCache (e.g. 6379 for Redis)."
  type        = number
}

variable "elasticache_outbound_port" {
  description = "Outbound port for ElastiCache."
  type        = number
}

variable "elasticache_outbound_cidr" {
  description = "CIDR block for outbound traffic from ElastiCache."
  type        = string
}

# --- DB subnet group (created in networking, consumed by RDS) ---
variable "db_subnet_group_name" {
  description = "Name of the DB subnet group used by the Aurora cluster."
  type        = string
}

###############################################################################
# ECS
###############################################################################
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
  description = "CPU units for the ECS task (Fargate values, e.g. \"512\")."
  type        = string
}

variable "memory" {
  description = "Memory (MiB) for the ECS task (Fargate values, e.g. \"1024\")."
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
  description = "Protocol for the container port mapping (e.g. tcp)."
  type        = string
}

variable "network_mode" {
  description = "Network mode for ECS tasks (awsvpc for Fargate)."
  type        = string
}

variable "health_check_path" {
  description = "HTTP path the ALB uses for target group health checks."
  type        = string
  default     = "/"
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

###############################################################################
# CloudWatch
###############################################################################
variable "log_group_name" {
  description = "Name of the CloudWatch log group used by the ECS tasks."
  type        = string
  default     = "platform-ecs-logs"
}

variable "retention_days" {
  description = "Retention period (days) for the CloudWatch log group."
  type        = number
  default     = 30
}

###############################################################################
# WAF
###############################################################################
variable "waf_web_acl_name" {
  description = "Name of the WAFv2 WebACL associated with the ALB."
  type        = string
}

###############################################################################
# ElastiCache (Redis)
###############################################################################
variable "elasticache_subnet_group_name" {
  description = "Name of the ElastiCache subnet group."
  type        = string
  default     = "platform-redis-subnet-group"
}

variable "elasticache_subnet_group_description" {
  description = "Description of the ElastiCache subnet group."
  type        = string
  default     = "Subnet group for the platform Redis cluster"
}

variable "elasticache_replication_group_id" {
  description = "Identifier for the ElastiCache replication group."
  type        = string
  default     = "platform-redis"
}

variable "elasticache_replication_group_description" {
  description = "Description for the ElastiCache replication group."
  type        = string
  default     = "Platform Redis replication group"
}

variable "elasticache_node_type" {
  description = "Node type for the Redis cluster (e.g. cache.t4g.micro)."
  type        = string
  default     = "cache.t4g.micro"
}

variable "elasticache_engine_version" {
  description = "Redis engine version."
  type        = string
  default     = "7.0"
}

variable "elasticache_port" {
  description = "Port the Redis cluster listens on."
  type        = number
  default     = 6379
}

variable "elasticache_parameter_group_family" {
  description = "ElastiCache parameter group family (must match the engine version, e.g. redis7)."
  type        = string
  default     = "redis7"
}

variable "elasticache_num_node_groups" {
  description = "Number of node groups (shards) in the Redis cluster."
  type        = number
  default     = 1
}

variable "elasticache_replicas_per_node_group" {
  description = "Number of read replicas per shard."
  type        = number
  default     = 1
}

###############################################################################
# RDS Aurora (MySQL)
###############################################################################
variable "db_cluster_identifier" {
  description = "Identifier for the Aurora cluster."
  type        = string
  default     = "platform-aurora-cluster"
}

variable "db_instance_count" {
  description = "Number of Aurora instances in the cluster."
  type        = number
  default     = 2
}

variable "rds_instance_class" {
  description = "Instance class for the Aurora instances (e.g. db.r5.large)."
  type        = string
  default     = "db.r5.large"
}

variable "database_name" {
  description = "Name of the initial database created in the cluster."
  type        = string
  default     = "appdb"
}

variable "rds_master_username" {
  description = "Master username for the Aurora cluster."
  type        = string
  default     = "admin"
}

variable "rds_master_password" {
  description = "Master password for the Aurora cluster. Supply via TF_VAR_rds_master_password or a secrets manager — never commit it."
  type        = string
  sensitive   = true
}

variable "rds_engine" {
  description = "Aurora engine type."
  type        = string
  default     = "aurora-mysql"
}

variable "rds_engine_version" {
  description = "Aurora engine version."
  type        = string
  default     = "8.0.mysql_aurora.3.02.2"
}
