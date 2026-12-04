resource "aws_ecs_cluster" "studybuddy" {
  name = "studybuddy"
}

resource "aws_cloudwatch_log_group" "studybuddy" {
  name              = "/ecs/studybuddy"
  retention_in_days = 7
}

resource "aws_ecs_task_definition" "studybuddy" {
  family                   = "studybuddy"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"

  cpu    = "8192"
  memory = "16384"

  execution_role_arn = aws_iam_role.ecs_execution.arn
  task_role_arn      = aws_iam_role.ecs_task.arn

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }

  container_definitions = jsonencode([
    {
      name      = "llm"
      image     = "${aws_ecr_repository.llm.repository_url}:${var.image_tag}"
      essential = true
      cpu       = 6144
      memory    = 12288

      portMappings = [
        {
          containerPort = 8000
          protocol      = "tcp"
        }
      ]

      healthCheck = {
        command = [
          "CMD-SHELL",
          "curl -f http://localhost:8000/health || exit 1"
        ]

        interval    = 10
        timeout     = 5
        retries     = 10
        startPeriod = 100
      }

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.studybuddy.name
          awslogs-region        = var.region
          awslogs-stream-prefix = "llm"
        }
      }
    },
    {
      name      = "backend"
      image     = "${aws_ecr_repository.backend.repository_url}:${var.image_tag}"
      essential = true
      cpu       = 2048
      memory    = 4096

      portMappings = [
        {
          containerPort = 8080
          protocol      = "tcp"
        }
      ]

      dependsOn = [
        {
          containerName = "llm"
          condition     = "HEALTHY"
        }
      ]

      environment = [
        {
          name  = "LLM_URL"
          value = "http://localhost:8000"
        },
        {
          name  = "MODEL_NAME"
          value = "qwen3-1.7b"
        },
        {
          name  = "COGNITO_ISSUER"
          value = "https://cognito-idp.${var.region}.amazonaws.com/${aws_cognito_user_pool.this.id}"
        },
        {
          name  = "COGNITO_CLIENT_ID"
          value = aws_cognito_user_pool_client.web.id
        },
        {
          name  = "AWS_REGION"
          value = var.region
        },
        {
          name  = "DECKS_TABLE"
          value = aws_dynamodb_table.decks.name
        }
      ]

      healthCheck = {
        command = [
          "CMD-SHELL",
          "python -c \"import urllib.request; urllib.request.urlopen('http://localhost:8080/health', timeout=5)\""
        ]

        interval    = 30
        timeout     = 10
        retries     = 3
        startPeriod = 60
      }

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.studybuddy.name
          awslogs-region        = var.region
          awslogs-stream-prefix = "backend"
        }
      }
    }
  ])

  depends_on = [
    aws_iam_role_policy_attachment.ecs_execution,
    aws_iam_role_policy.decks_access
  ]
}
