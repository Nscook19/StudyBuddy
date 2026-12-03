resource "aws_cloudfront_vpc_origin" "backend" {
  vpc_origin_endpoint_config {
    name                   = "studybuddy-backend"
    arn                    = aws_lb.studybuddy.arn
    http_port              = 80
    https_port             = 443
    origin_protocol_policy = "http-only"

    origin_ssl_protocols {
      items    = ["TLSv1.2"]
      quantity = 1
    }
  }

  depends_on = [
    aws_lb_listener.http,
    aws_security_group.alb
  ]
}
