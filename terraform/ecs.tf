module "ecs" {
  source = "terraform-aws-modules/ecs/aws"
  cluster_name = "holiday-card"
  cluster_capacity_providers = ["FARGATE", "FARGATE_SPOT"]
  default_capacity_provider_strategy = {
    FARGATE = {
      weight = 50
      base   = 1
    }
    FARGATE_SPOT = {
      weight = 50
    }
  }

  services = {
    holiday-card = {
      cpu    = 256
      memory = 512
      container_definitions = {
        holiday-card = {
          cpu       = 256
          memory    = 512
          essential = true
          image     = data.aws_ecr_image.holiday_card_app.image_uri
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
          autoscaling_min_capacity = 1
          autoscaling_max_capacity = 4
          autoscaling_policies = {
                  cpu = {
                  policy_type = "TargetTrackingScaling"
                  target_tracking_scaling_policy_configuration = {
                  predefined_metric_specification = {
                  predefined_metric_type = "ECSServiceAverageCPUUtilization"
                  }
                 target_value = 50
               }
             }
          }
        }
      }

    create_task_exec_iam_role = false
    task_exec_iam_role_arn    = aws_iam_role.ecs_task_execution.arn
    create_tasks_iam_role     = false
    tasks_iam_role_arn        = aws_iam_role.ecs_task_role.arn
      volume = {
        website-documents = {
          s3files_volume_configuration = {
            access_point_arn = aws_s3files_access_point.holiday_card_ECR.arn
            file_system_arn  = aws_s3files_file_system.holiday_card_ECR.arn
          }
        }
      }

      load_balancer = {
        service = {
          target_group_arn = module.alb.target_groups.ecs-app.arn
          container_name   = "holiday-card"
          container_port   = 80
        }
      }

      subnet_ids = module.vpc.private_subnets

      security_group_ingress_rules = {
        alb_3000 = {
          description                  = "Service port"
          from_port                    = 80
          to_port                      = 80
          ip_protocol                  = "tcp"
          referenced_security_group_id = module.alb.security_group_id
        }
      }
      security_group_egress_rules = {
        all = {
          ip_protocol = "-1"
          cidr_ipv4   = "0.0.0.0/0"
        }
      }
    }
  }

  tags = {
    Environment = "Dev"
    Terraform = "true"
  }
}

data "aws_ecr_image" "holiday_card_app" {
  repository_name = "lab/holiday-card"
  image_tag       = var.holiday_card_ct_image
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution" {
  role       = aws_iam_role.ecs_task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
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
}
