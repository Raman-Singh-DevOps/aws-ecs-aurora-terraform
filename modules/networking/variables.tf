variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
}

variable "vpc_name" {
  description = "Name tag for the VPC."
  type        = string
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for the public subnets (one per AZ)."
  type        = list(string)
}

variable "public_subnet_name" {
  description = "Name prefix for the public subnets."
  type        = string
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for the private subnets (one per AZ)."
  type        = list(string)
}

variable "private_subnet_name" {
  description = "Name prefix for the private subnets."
  type        = string
}

variable "availability_zones" {
  description = "Availability zones for the subnets. Length must match the subnet CIDR lists."
  type        = list(string)
}

variable "public_route_table_name" {
  description = "Name tag for the public route table."
  type        = string
}

variable "private_route_table_name" {
  description = "Name tag for the private route table."
  type        = string
}

variable "internet_gateway_name" {
  description = "Name tag for the internet gateway."
  type        = string
}

variable "elastic_ip_name" {
  description = "Name tag for the NAT gateway's Elastic IP."
  type        = string
}

variable "nat_gateway_name" {
  description = "Name tag for the NAT gateway."
  type        = string
}

# --- ECS security group ---
variable "ecs_security_group_name" {
  description = "Name of the ECS security group."
  type        = string
}

variable "ecs_inbound_port" {
  description = "Inbound port for ECS (traffic allowed from the load balancer SG)."
  type        = number
}

variable "ecs_outbound_port" {
  description = "Outbound port for ECS."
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

# --- ALB target groups / listener ---
variable "service_count" {
  description = "Number of ECS services (one target group is created per service)."
  type        = number
}

variable "container_port" {
  description = "Port the containers listen on; used as the target group / health-check port."
  type        = number
}

variable "health_check_path" {
  description = "HTTP path the ALB uses for target group health checks."
  type        = string
  default     = "/"
}

# --- RDS security group ---
variable "rds_sg_name" {
  description = "Name of the RDS security group."
  type        = string
}

variable "rds_inbound_port" {
  description = "Inbound port for the RDS security group."
  type        = number
}

variable "rds_outbound_port" {
  description = "Outbound port for the RDS security group."
  type        = number
}

variable "rds_outbound_cidr" {
  description = "CIDR block for outbound traffic from the RDS security group."
  type        = string
}

# --- ElastiCache security group ---
variable "elasticache_sg_name" {
  description = "Name of the ElastiCache security group."
  type        = string
}

variable "elasticache_inbound_port" {
  description = "Inbound port for the ElastiCache security group."
  type        = number
}

variable "elasticache_outbound_port" {
  description = "Outbound port for the ElastiCache security group."
  type        = number
}

variable "elasticache_outbound_cidr" {
  description = "CIDR block for outbound traffic from the ElastiCache security group."
  type        = string
}

# --- DB subnet group ---
variable "db_subnet_group_name" {
  description = "Name of the DB subnet group for the Aurora cluster."
  type        = string
}
