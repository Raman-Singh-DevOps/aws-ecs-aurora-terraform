###############################################################################
# VPC
###############################################################################
resource "aws_vpc" "this" {
  cidr_block = var.vpc_cidr

  tags = {
    Name = var.vpc_name
  }
}

# Public subnets — one per AZ. Hosts the NAT gateway and the public ALB.
resource "aws_subnet" "public" {
  count             = length(var.public_subnet_cidrs)
  vpc_id            = aws_vpc.this.id
  cidr_block        = var.public_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = {
    Name = "${var.public_subnet_name}-${count.index + 1}"
  }
}

# Private subnets — one per AZ. Hosts ECS tasks, Aurora and Redis.
resource "aws_subnet" "private" {
  count             = length(var.private_subnet_cidrs)
  vpc_id            = aws_vpc.this.id
  cidr_block        = var.private_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = {
    Name = "${var.private_subnet_name}-${count.index + 1}"
  }
}

###############################################################################
# Routing
###############################################################################
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = var.public_route_table_name
  }
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = var.private_route_table_name
  }
}

resource "aws_route_table_association" "public" {
  count          = length(var.public_subnet_cidrs)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private" {
  count          = length(var.private_subnet_cidrs)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = var.internet_gateway_name
  }
}

resource "aws_eip" "nat" {
  domain = "vpc"

  tags = {
    Name = var.elastic_ip_name
  }
}

# NAT lives in the first public subnet and gives private subnets egress.
resource "aws_nat_gateway" "this" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public[0].id

  tags = {
    Name = var.nat_gateway_name
  }

  depends_on = [aws_internet_gateway.this]
}

# Private subnets reach the internet through the NAT gateway.
resource "aws_route" "private_nat" {
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.this.id
}

# Public subnets reach the internet directly through the IGW.
resource "aws_route" "public_igw" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this.id
}

###############################################################################
# Security groups
###############################################################################

# Load balancer: open to the internet on the configured ports.
resource "aws_security_group" "load_balancer" {
  name        = var.load_balancer_sg_name
  description = "Security group for the Application Load Balancer"
  vpc_id      = aws_vpc.this.id

  # One ingress rule per configured port (e.g. 80 and 443).
  dynamic "ingress" {
    for_each = var.load_balancer_inbound_port
    content {
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = [var.load_balancer_inbound_cidr]
    }
  }

  egress {
    from_port   = var.load_balancer_outbound_port
    to_port     = var.load_balancer_outbound_port
    protocol    = "-1"
    cidr_blocks = [var.load_balancer_outbound_cidr]
  }

  tags = {
    Name = var.load_balancer_sg_name
  }
}

# ECS tasks: only accept traffic coming from the load balancer.
resource "aws_security_group" "ecs" {
  name        = var.ecs_security_group_name
  description = "Security group for ECS tasks"
  vpc_id      = aws_vpc.this.id

  ingress {
    from_port       = var.ecs_inbound_port
    to_port         = var.ecs_inbound_port
    protocol        = "-1"
    security_groups = [aws_security_group.load_balancer.id]
  }

  egress {
    from_port   = var.ecs_outbound_port
    to_port     = var.ecs_outbound_port
    protocol    = "-1"
    cidr_blocks = [var.ecs_outbound_cidr]
  }

  tags = {
    Name = var.ecs_security_group_name
  }
}

# RDS: only accept traffic from the ECS tasks.
resource "aws_security_group" "rds" {
  name        = var.rds_sg_name
  description = "Security group for the Aurora cluster"
  vpc_id      = aws_vpc.this.id

  ingress {
    from_port       = var.rds_inbound_port
    to_port         = var.rds_inbound_port
    protocol        = "tcp"
    security_groups = [aws_security_group.ecs.id]
  }

  egress {
    from_port   = var.rds_outbound_port
    to_port     = var.rds_outbound_port
    protocol    = "-1"
    cidr_blocks = [var.rds_outbound_cidr]
  }

  tags = {
    Name = var.rds_sg_name
  }
}

# ElastiCache: only accept traffic from the ECS tasks.
resource "aws_security_group" "elastic_cache" {
  name        = var.elasticache_sg_name
  description = "Security group for the Redis cluster"
  vpc_id      = aws_vpc.this.id

  ingress {
    from_port       = var.elasticache_inbound_port
    to_port         = var.elasticache_inbound_port
    protocol        = "tcp"
    security_groups = [aws_security_group.ecs.id]
  }

  egress {
    from_port   = var.elasticache_outbound_port
    to_port     = var.elasticache_outbound_port
    protocol    = "-1"
    cidr_blocks = [var.elasticache_outbound_cidr]
  }

  tags = {
    Name = var.elasticache_sg_name
  }
}

###############################################################################
# Application Load Balancer (public — lives in the public subnets)
###############################################################################
resource "aws_lb" "this" {
  name               = var.load_balancer_name
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.load_balancer.id]
  subnets            = aws_subnet.public[*].id

  tags = {
    Name = var.load_balancer_name
  }
}

# One target group per ECS service. target_type = "ip" is required for Fargate
# (awsvpc) tasks, which register by IP rather than by EC2 instance.
resource "aws_lb_target_group" "this" {
  count       = var.service_count
  name        = "${var.load_balancer_name}-tg-${count.index + 1}"
  port        = var.container_port
  protocol    = "HTTP"
  vpc_id      = aws_vpc.this.id
  target_type = "ip"

  health_check {
    path                = var.health_check_path
    protocol            = "HTTP"
    matcher             = "200"
    healthy_threshold   = 2
    unhealthy_threshold = 3
    interval            = 30
    timeout             = 5
  }

  tags = {
    Name = "${var.load_balancer_name}-tg-${count.index + 1}"
  }
}

# HTTP listener on port 80. The first service is the default target; any
# additional services are routed by path via the listener rules below.
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this[0].arn
  }
}

# Path-based routing for services beyond the first (e.g. /app-2/* -> service 2).
resource "aws_lb_listener_rule" "this" {
  count        = var.service_count > 1 ? var.service_count - 1 : 0
  listener_arn = aws_lb_listener.http.arn
  priority     = count.index + 1

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this[count.index + 1].arn
  }

  condition {
    path_pattern {
      values = ["/app-${count.index + 2}/*"]
    }
  }
}

###############################################################################
# DB subnet group (consumed by the rds_aurora module)
###############################################################################
resource "aws_db_subnet_group" "this" {
  name        = var.db_subnet_group_name
  description = "Subnet group for the Aurora cluster"
  subnet_ids  = aws_subnet.private[*].id

  tags = {
    Name = var.db_subnet_group_name
  }
}
