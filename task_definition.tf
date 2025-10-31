# ECSタスク定義（初期セットアップ用）
# 注意: この定義は初回作成時のみ使用され、その後は別リポジトリで管理されます
resource "aws_ecs_task_definition" "app" {
  family                   = var.ecs_task_definition_family
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = aws_iam_role.ecs_task_execution.arn

  container_definitions = jsonencode([
    {
      name      = var.alb_container_name
      image     = "public.ecr.aws/docker/library/nginx:alpine"
      essential = true

      portMappings = [
        {
          containerPort = var.alb_container_port
          protocol      = "tcp"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = "/ecs/${var.project_name}-${var.environment}/nginx"
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "nginx"
        }
      }
    }
  ])

  tags = {
    Name = "${var.project_name}-${var.environment}-task-def"
  }

  # タスク定義は別リポジトリで管理されるため、変更を無視
  lifecycle {
    ignore_changes = all
  }
}

# CloudWatch Logs グループ（nginx用）
resource "aws_cloudwatch_log_group" "nginx" {
  name              = "/ecs/${var.project_name}-${var.environment}/nginx"
  retention_in_days = 7

  tags = {
    Name = "${var.project_name}-${var.environment}-nginx-logs"
  }
}

# CloudWatch Logs グループ（アプリケーション用）
resource "aws_cloudwatch_log_group" "app" {
  name              = "/ecs/${var.project_name}-${var.environment}/app"
  retention_in_days = 7

  tags = {
    Name = "${var.project_name}-${var.environment}-app-logs"
  }
}

# ECSタスク実行ロール
resource "aws_iam_role" "ecs_task_execution" {
  name = "${var.project_name}-${var.environment}-ecs-task-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-${var.environment}-ecs-task-execution-role"
  }
}

# ECSタスク実行ロールにポリシーをアタッチ
resource "aws_iam_role_policy_attachment" "ecs_task_execution" {
  role       = aws_iam_role.ecs_task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}
