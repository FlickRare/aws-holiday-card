resource "aws_ecs_cluster" "holiday-card" {
  name = "holiday-card-ECS-cluster"

  setting {
    name  = "containerInsights"
    value = "enabled"
  }
}

data "aws_ecr_image" "holiday_card_app" {
  repository_name = "lab/holiday-card"
  image_tag       = var.holiday_card_ct_image
}

resource "aws_ecs_task_definition" "holiday-card" {
  family                   = "holiday-card"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 256
  memory                   = 512 
  execution_role_arn       = aws_iam_role.ecs_task_execution.arn
  task_role_arn            = aws_iam_role.ecs_task_role.arn
  container_definitions    = jsonencode([
    {
      name         = "flask-app"
      image        = "${data.aws_ecr_image.holiday_card_app.image_uri}"
      cpu          = 256
      memory       = 512
      essential    = true
      portMappings = [
        {
          containerPort = 80
          hostPort      = 80
        }
      ]
      mountPoints = [
        {
        sourceVolume  = "website-documents"
        containerPath = "/mnt/app"
        readOnly      = true
        }
      ]
    }
  ])

  volume {
    name = "website-documents"
    s3files_volume_configuration {
      access_point_arn = aws_s3files_access_point.holiday_card_ECR.arn
      file_system_arn  = aws_s3files_file_system.holiday_card_ECR.arn
    }
  }
}

resource "aws_iam_role_policy" "ecs_s3_access" {
  name = "ecs_s3_access"
  role = aws_iam_role.ecs_s3_access.id

  # Terraform's "jsonencode" function converts a
  # Terraform expression result to valid JSON syntax.
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = ["s3:GetObject*", "s3:PutObject*", "s3:DeleteObject*"]
        Effect   = "Allow"
        Resource = "${aws_s3_bucket.static-media.arn}/*"
      },
      {
        Action = ["s3:ListBucket","s3:GetBucketLocation"]
        Effect   = "Allow"
        Resource = "${aws_s3_bucket.static-media.arn}"
      }
    ]
  })
}

resource "aws_iam_role" "ecs_s3_access" {
  name = "ecs_s3_access"

  # Terraform's "jsonencode" function converts a
  # Terraform expression result to valid JSON syntax.
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Sid       = ""
        Principal = {
          Service = "elasticfilesystem.amazonaws.com"
        }
        Condition = {
            StringEquals = {
                "aws:SourceAccount" = data.aws_caller_identity.current.account_id
            }
        }
      },
    ]
  })

  tags = {
    Environment = "Dev"
    Terraform = "true"
  }
}

resource "aws_iam_role" "ecs_task_execution" {
  name = "ecs_task_execution"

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
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution" {
  role       = aws_iam_role.ecs_task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role" "ecs_task_role" {
  name = "holiday-card-ecs-task-role"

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
}

resource "aws_iam_role_policy" "ecs_task_s3files" {
  name = "ecs-task-s3files-access"
  role = aws_iam_role.ecs_task_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3files:ClientMount",
          "s3files:GetFileSystem",
          "s3files:GetMountTarget"
        ]
        Resource = [
          aws_s3files_file_system.holiday_card_ECR.arn,
          aws_s3files_access_point.holiday_card_ECR.arn
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:GetObjectVersion",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.static-media.arn,
          "${aws_s3_bucket.static-media.arn}/*"
        ]
      }
    ]
  })
}