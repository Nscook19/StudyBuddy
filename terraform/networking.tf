# Reuse the existing default VPC.
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }

  filter {
    name   = "default-for-az"
    values = ["true"]
  }

  filter {
    name = "availability-zone"
    values = [
      aws_subnet.private_a.availability_zone,
      aws_subnet.private_b.availability_zone
    ]
  }
}

# AWS-managed CloudFront prefix list.
data "aws_ec2_managed_prefix_list" "cloudfront" {
  name = "com.amazonaws.global.cloudfront.origin-facing"
}

# Security group for the application load balancer.
resource "aws_security_group" "alb" {
  name        = "studybuddy-alb"
  description = "StudyBuddy load balancer"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description     = "HTTP from CloudFront"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    prefix_list_ids = [data.aws_ec2_managed_prefix_list.cloudfront.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Security group for the ECS containers.
resource "aws_security_group" "ecs" {
  name        = "studybuddy-ecs"
  description = "StudyBuddy ECS containers"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description     = "Backend traffic from load balancer"
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
