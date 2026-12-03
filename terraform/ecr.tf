# Adapted from the professor's ECR Terraform example.

resource "aws_ecr_repository" "backend" {
  name                 = "studybuddy-backend"
  image_tag_mutability = "MUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_ecr_repository" "llm" {
  name                 = "studybuddy-llm"
  image_tag_mutability = "MUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }
}
