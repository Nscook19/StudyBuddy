resource "aws_lb" "studybuddy" {
  name               = "studybuddy-alb"
  internal           = true
  load_balancer_type = "application"

  security_groups = [aws_security_group.alb.id]

  subnets = [
    aws_subnet.private_a.id,
    aws_subnet.private_b.id
  ]

  idle_timeout = 300

  depends_on = [
    aws_route_table_association.private_a,
    aws_route_table_association.private_b
  ]
}

resource "aws_lb_target_group" "backend" {
  name        = "studybuddy-backend"
  port        = 8080
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = data.aws_vpc.default.id

  health_check {
    enabled             = true
    path                = "/health"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    timeout             = 10
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.studybuddy.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.backend.arn
  }
}
