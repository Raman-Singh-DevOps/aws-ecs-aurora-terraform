###############################################################################
# IAM roles
###############################################################################

# Trust policy shared by both roles: allow ECS tasks to assume the role.
data "aws_iam_policy_document" "ecs_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

# Execution role: used by the ECS agent to pull images from ECR and ship logs
# to CloudWatch. Backed by the AWS-managed execution policy.
resource "aws_iam_role" "task_execution" {
  name               = "${var.cluster_name}-task-execution"
  assume_role_policy = data.aws_iam_policy_document.ecs_assume_role.json
}

resource "aws_iam_role_policy_attachment" "task_execution" {
  role       = aws_iam_role.task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# Task role: assumed by the application containers themselves. Starts empty —
# attach app-specific policies (S3, SQS, etc.) here as needed.
resource "aws_iam_role" "task" {
  name               = "${var.cluster_name}-task"
  assume_role_policy = data.aws_iam_policy_document.ecs_assume_role.json
}

###############################################################################
# ECS cluster, ECR and tasks
###############################################################################
resource "aws_ecs_cluster" "this" {
  name = var.cluster_name
}

# One ECR repository per configured count, e.g. "<prefix>1", "<prefix>2".
resource "aws_ecr_repository" "this" {
  count = var.repository_count
  name  = "${var.repository_name_prefix}${count.index + 1}"
}

# Fargate task definitions. The awslogs driver writes to the CloudWatch log
# group and region passed in from the root module.
resource "aws_ecs_task_definition" "this" {
  count                    = var.task_definition_count
  family                   = "${var.task_definition_family}${count.index + 1}"
  execution_role_arn       = aws_iam_role.task_execution.arn
  task_role_arn            = aws_iam_role.task.arn
  network_mode             = var.network_mode
  requires_compatibilities = [var.requires_compatibilities]
  cpu                      = tonumber(var.cpu)
  memory                   = tonumber(var.memory)

  container_definitions = jsonencode([
    {
      name      = "container${count.index + 1}"
      image     = "${aws_ecr_repository.this[count.index].repository_url}:latest"
      cpu       = 0
      essential = true
      portMappings = [
        {
          containerPort = var.container_port
          hostPort      = var.host_port
          protocol      = var.protocol
        }
      ]
      environment = []
      mountPoints = []
      volumesFrom = []
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = var.log_group_name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "ecs"
        }
      }
    }
  ])
}

# One service per configured count, each running the matching task definition
# and registered with the matching ALB target group.
resource "aws_ecs_service" "this" {
  count           = var.service_count
  name            = "${var.service_name_prefix}${count.index + 1}"
  cluster         = aws_ecs_cluster.this.id
  task_definition = aws_ecs_task_definition.this[count.index].arn
  desired_count   = var.service_desired_count
  launch_type     = var.requires_compatibilities

  network_configuration {
    subnets         = var.private_subnet_ids
    security_groups = [var.ecs_security_group_id]
  }

  # Register the service's tasks with their ALB target group so the load
  # balancer actually routes traffic to them.
  load_balancer {
    target_group_arn = var.target_group_arns[count.index]
    container_name   = "container${count.index + 1}"
    container_port   = var.container_port
  }

  depends_on = [aws_iam_role_policy_attachment.task_execution]
}
