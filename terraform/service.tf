resource "aws_ecs_service" "studybuddy" {
  name            = "studybuddy"
  cluster         = aws_ecs_cluster.studybuddy.id
  task_definition = aws_ecs_task_definition.studybuddy.arn

  desired_count = 1
  launch_type   = "FARGATE"

  health_check_grace_period_seconds = 180

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  network_configuration {
    subnets          = data.aws_subnets.default.ids
    security_groups  = [aws_security_group.ecs.id]
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.backend.arn
    container_name   = "backend"
    container_port   = 8080
  }

  depends_on = [
    aws_lb_listener.http
  ]
}
