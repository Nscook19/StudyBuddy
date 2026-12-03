# SNS topic for StudyBuddy monitoring alerts.
resource "aws_sns_topic" "alerts" {
  name = "studybuddy-alerts"
}

# Send monitoring alerts to the configured email address.
resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

# Monitor sustained high CPU utilization in ECS.
resource "aws_cloudwatch_metric_alarm" "ecs_cpu" {
  alarm_name          = "studybuddy-high-cpu"
  alarm_description   = "StudyBuddy ECS CPU utilization is above 80 percent."
  comparison_operator = "GreaterThanThreshold"

  namespace   = "AWS/ECS"
  metric_name = "CPUUtilization"
  statistic   = "Average"

  period             = 60
  evaluation_periods = 5
  threshold          = 80
  treat_missing_data = "notBreaching"

  dimensions = {
    ClusterName = aws_ecs_cluster.studybuddy.name
    ServiceName = aws_ecs_service.studybuddy.name
  }

  alarm_actions = [aws_sns_topic.alerts.arn]
  ok_actions    = [aws_sns_topic.alerts.arn]
}

# Monitor unhealthy backend targets behind the load balancer.
resource "aws_cloudwatch_metric_alarm" "unhealthy_targets" {
  alarm_name          = "studybuddy-unhealthy-targets"
  alarm_description   = "StudyBuddy has an unhealthy backend target."
  comparison_operator = "GreaterThanOrEqualToThreshold"

  namespace   = "AWS/ApplicationELB"
  metric_name = "UnHealthyHostCount"
  statistic   = "Maximum"

  period             = 60
  evaluation_periods = 2
  threshold          = 1
  treat_missing_data = "notBreaching"

  dimensions = {
    LoadBalancer = aws_lb.studybuddy.arn_suffix
    TargetGroup  = aws_lb_target_group.backend.arn_suffix
  }

  alarm_actions = [aws_sns_topic.alerts.arn]
  ok_actions    = [aws_sns_topic.alerts.arn]
}
