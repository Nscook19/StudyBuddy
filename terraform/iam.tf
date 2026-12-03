# Allows ECS tasks to assume IAM roles.
data "aws_iam_policy_document" "ecs_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

# Allows ECS to pull container images and write logs.
resource "aws_iam_role" "ecs_execution" {
  name               = "studybuddy-ecs-execution"
  assume_role_policy = data.aws_iam_policy_document.ecs_assume_role.json
}

resource "aws_iam_role_policy_attachment" "ecs_execution" {
  role       = aws_iam_role.ecs_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# Allows the running application to access AWS resources.
resource "aws_iam_role" "ecs_task" {
  name               = "studybuddy-ecs-task"
  assume_role_policy = data.aws_iam_policy_document.ecs_assume_role.json
}

# Only allow the database operations StudyBuddy needs.
resource "aws_iam_role_policy" "decks_access" {
  name = "studybuddy-decks-access"
  role = aws_iam_role.ecs_task.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "dynamodb:PutItem",
          "dynamodb:Query"
        ]

        Resource = aws_dynamodb_table.decks.arn
      }
    ]
  })
}
