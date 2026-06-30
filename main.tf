###############################################################################
# Root module — wires the building blocks together.
#
# Flow of dependencies:
#   networking ──┬─> ecs        (subnets + security group)
#                ├─> rds_aurora  (subnets + db subnet group + security group)
#                ├─> elastic_cache (subnets + security group)
#                └─> waf         (ALB ARN)
#   cloudwatch_log_group ─> ecs  (log group for the awslogs driver)
###############################################################################

# ---------------------------------------------------------------------------
# Networking: VPC, public/private subnets, NAT/IGW, ALB and all security groups
# ---------------------------------------------------------------------------
module "networking" {
  source = "./modules/networking"

  vpc_cidr             = var.vpc_cidr
  vpc_name             = var.vpc_name
  public_subnet_cidrs  = var.public_subnet_cidrs
  public_subnet_name   = var.public_subnet_name
  private_subnet_cidrs = var.private_subnet_cidrs
  private_subnet_name  = var.private_subnet_name
  availability_zones   = var.availability_zones

  public_route_table_name  = var.public_route_table_name
  private_route_table_name = var.private_route_table_name
  internet_gateway_name    = var.internet_gateway_name
  elastic_ip_name          = var.elastic_ip_name
  nat_gateway_name         = var.nat_gateway_name

  ecs_security_group_name = var.ecs_security_group_name
  ecs_inbound_port        = var.ecs_inbound_port
  ecs_outbound_port       = var.ecs_outbound_port
  ecs_outbound_cidr       = var.ecs_outbound_cidr

  load_balancer_sg_name       = var.load_balancer_sg_name
  load_balancer_inbound_port  = var.load_balancer_inbound_port
  load_balancer_inbound_cidr  = var.load_balancer_inbound_cidr
  load_balancer_outbound_port = var.load_balancer_outbound_port
  load_balancer_outbound_cidr = var.load_balancer_outbound_cidr
  load_balancer_name          = var.load_balancer_name

  rds_sg_name       = var.rds_sg_name
  rds_inbound_port  = var.rds_inbound_port
  rds_outbound_port = var.rds_outbound_port
  rds_outbound_cidr = var.rds_outbound_cidr

  elasticache_sg_name       = var.elasticache_sg_name
  elasticache_inbound_port  = var.elasticache_inbound_port
  elasticache_outbound_port = var.elasticache_outbound_port
  elasticache_outbound_cidr = var.elasticache_outbound_cidr

  db_subnet_group_name = var.db_subnet_group_name

  # ALB target groups / listener (one target group per ECS service).
  service_count     = var.service_count
  container_port    = var.container_port
  health_check_path = var.health_check_path
}

# ---------------------------------------------------------------------------
# CloudWatch log group used by the ECS tasks (created before ECS so the
# awslogs driver has a destination to write to).
# ---------------------------------------------------------------------------
module "cloudwatch_log_group" {
  source = "./modules/cloudwatch_log_group"

  log_group_name = var.log_group_name
  retention_days = var.retention_days
}

# ---------------------------------------------------------------------------
# ECS: cluster, ECR repositories, Fargate task definitions and services.
# ---------------------------------------------------------------------------
module "ecs" {
  source = "./modules/ecs"

  cluster_name           = var.cluster_name
  repository_count       = var.repository_count
  repository_name_prefix = var.repository_name_prefix
  task_definition_count  = var.task_definition_count
  task_definition_family = var.task_definition_family
  cpu                    = var.cpu
  memory                 = var.memory
  container_port         = var.container_port
  host_port              = var.host_port
  protocol               = var.protocol

  network_mode             = var.network_mode
  requires_compatibilities = var.requires_compatibilities

  service_count         = var.service_count
  service_name_prefix   = var.service_name_prefix
  service_desired_count = var.service_desired_count

  # Tasks run in the private subnets and use the dedicated ECS security group.
  private_subnet_ids    = module.networking.private_subnet_ids
  ecs_security_group_id = module.networking.ecs_security_group_id

  # Register each service with its ALB target group.
  target_group_arns = module.networking.target_group_arns

  # Wire the awslogs driver to the CloudWatch log group and the active region.
  aws_region     = var.aws_region
  log_group_name = module.cloudwatch_log_group.log_group_name

  # Ensure the ALB listener/target groups exist before services register.
  depends_on = [module.networking]
}

# ---------------------------------------------------------------------------
# WAFv2: a regional WebACL associated with the Application Load Balancer.
# ---------------------------------------------------------------------------
module "waf" {
  source = "./modules/waf"

  waf_web_acl_name = var.waf_web_acl_name
  alb_arn          = module.networking.load_balancer_arn
}

# ---------------------------------------------------------------------------
# ElastiCache (Redis): a single replication group in the private subnets.
# ---------------------------------------------------------------------------
module "elastic_cache" {
  source = "./modules/elastic_cache"

  subnet_group_name        = var.elasticache_subnet_group_name
  subnet_group_description = var.elasticache_subnet_group_description
  subnet_ids               = module.networking.private_subnet_ids
  security_group_id        = module.networking.elastic_cache_security_group_id

  replication_group_id          = var.elasticache_replication_group_id
  replication_group_description = var.elasticache_replication_group_description
  node_type                     = var.elasticache_node_type
  engine_version                = var.elasticache_engine_version
  port                          = var.elasticache_port
  parameter_group_family        = var.elasticache_parameter_group_family
  num_node_groups               = var.elasticache_num_node_groups
  replicas_per_node_group       = var.elasticache_replicas_per_node_group
}

# ---------------------------------------------------------------------------
# Aurora (MySQL): a cluster with N instances in the private subnets, reusing
# the DB subnet group and security group created by the networking module.
# ---------------------------------------------------------------------------
module "rds_aurora" {
  source = "./modules/rds_aurora"

  cluster_identifier   = var.db_cluster_identifier
  db_instance_count    = var.db_instance_count
  instance_class       = var.rds_instance_class
  database_name        = var.database_name
  master_username      = var.rds_master_username
  master_password      = var.rds_master_password
  engine               = var.rds_engine
  engine_version       = var.rds_engine_version
  availability_zones   = var.availability_zones
  db_subnet_group_name = module.networking.db_subnet_group_name
  rds_sg_id            = module.networking.rds_sg_id
}
