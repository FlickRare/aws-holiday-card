module "ecs" {
  source = "terraform-aws-modules/ecs/aws"

  cluster_name = "holiday-card"

  cluster_configuration = {
    execute_command_configuration = {
      logging = "OVERRIDE"
      log_configuration = {
        cloud_watch_log_group_name = "/aws/ecs/aws-ec2"
      }
    }
  }

  # Cluster capacity providers
  cluster_capacity_providers = ["FARGATE", "FARGATE_SPOT"]
  default_capacity_provider_strategy = {
    FARGATE = {
      weight = 50
      base   = 20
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
        }
      }

      volume = {
        name = "website-documents"
        s3files_volume_configuration = {
        access_point_arn = aws_s3files_access_point.holiday_card_ECR.arn
        file_system_arn  = aws_s3files_file_system.holiday_card_ECR.arn
        }
      }

      service_connect_configuration = {
        namespace = "example"
        service = [{
          client_alias = {
            port     = 80
            dns_name = "ecs-sample"
          }
          port_name      = "ecs-sample"
          discovery_name = "ecs-sample"
        }]
      }

      load_balancer = {
        service = {
          target_group_arn = "arn:aws:elasticloadbalancing:eu-west-1:1234567890:targetgroup/bluegreentarget1/209a844cd01825a4"
          container_name   = "ecs-sample"
          container_port   = 80
        }
      }

      subnet_ids = ["subnet-abcde012", "subnet-bcde012a", "subnet-fghi345a"]

      security_group_ingress_rules = {
        alb_3000 = {
          description                  = "Service port"
          from_port                    = local.container_port
          ip_protocol                  = "tcp"
          referenced_security_group_id = "sg-12345678"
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
    Environment = "Development"
    Project     = "Example"
  }
}

data "aws_ecr_image" "holiday_card_app" {
  repository_name = "lab/holiday-card"
  image_tag       = var.holiday_card_ct_image
}