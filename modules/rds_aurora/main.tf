###############################################################################
# Aurora (MySQL) cluster.
# The DB subnet group is created by the networking module and passed in by
# name, so the database lands in the private subnets.
###############################################################################

resource "aws_rds_cluster" "this" {
  cluster_identifier     = var.cluster_identifier
  engine                 = var.engine
  engine_version         = var.engine_version
  availability_zones     = var.availability_zones
  database_name          = var.database_name
  master_username        = var.master_username
  master_password        = var.master_password
  db_subnet_group_name   = var.db_subnet_group_name
  vpc_security_group_ids = [var.rds_sg_id]
  skip_final_snapshot    = true
}

resource "aws_rds_cluster_instance" "this" {
  count                = var.db_instance_count
  identifier           = "${var.cluster_identifier}-instance-${count.index + 1}"
  cluster_identifier   = aws_rds_cluster.this.id
  engine               = var.engine
  engine_version       = var.engine_version
  instance_class       = var.instance_class
  db_subnet_group_name = var.db_subnet_group_name
}
