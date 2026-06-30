output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets."
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets."
  value       = aws_subnet.private[*].id
}

output "availability_zones" {
  description = "Availability zones the subnets are spread across."
  value       = var.availability_zones
}

output "public_route_table_id" {
  description = "ID of the public route table."
  value       = aws_route_table.public.id
}

output "private_route_table_id" {
  description = "ID of the private route table."
  value       = aws_route_table.private.id
}

output "internet_gateway_id" {
  description = "ID of the internet gateway."
  value       = aws_internet_gateway.this.id
}

output "nat_gateway_id" {
  description = "ID of the NAT gateway."
  value       = aws_nat_gateway.this.id
}

output "ecs_security_group_id" {
  description = "ID of the ECS security group."
  value       = aws_security_group.ecs.id
}

output "load_balancer_sg_id" {
  description = "ID of the load balancer security group."
  value       = aws_security_group.load_balancer.id
}

output "load_balancer_name" {
  description = "Name of the Application Load Balancer."
  value       = aws_lb.this.name
}

output "load_balancer_arn" {
  description = "ARN of the Application Load Balancer."
  value       = aws_lb.this.arn
}

output "target_group_arns" {
  description = "ARNs of the ALB target groups (one per ECS service)."
  value       = aws_lb_target_group.this[*].arn
}

output "alb_listener_arn" {
  description = "ARN of the HTTP listener on the ALB."
  value       = aws_lb_listener.http.arn
}

output "rds_sg_id" {
  description = "ID of the RDS security group."
  value       = aws_security_group.rds.id
}

output "elastic_cache_security_group_id" {
  description = "ID of the ElastiCache security group."
  value       = aws_security_group.elastic_cache.id
}

output "db_subnet_group_name" {
  description = "Name of the DB subnet group."
  value       = aws_db_subnet_group.this.name
}
