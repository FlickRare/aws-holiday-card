module "alb" {
  source = "terraform-aws-modules/alb/aws"

  name    = "holiday-card"
  vpc_id  = module.vpc.vpc_id
  subnets = module.vpc.public_subnets

  # Security Group
  security_group_ingress_rules = {
    # all_http = {
    #   from_port      = 80
    #   to_port        = 80
    #   ip_protocol    = "tcp"
    #   description    = "HTTP web traffic from cloudfront"
    #   prefix_list_id = "com.amazonaws.global.cloudfront.origin-facing"
    # }
    all_https = {
      from_port      = 443
      to_port        = 443
      ip_protocol    = "tcp"
      description    = "HTTPS web traffic cloud front"
      prefix_list_id = data.aws_ec2_managed_prefix_list.cloudfront.id
    }
  }
  security_group_egress_rules = {
    all = {
      ip_protocol = "-1"
      cidr_ipv4   = "10.0.0.0/16"
    }
  }

#   access_logs = {
#     bucket = "my-alb-logs"
#   }

   listeners = {
    ex-https = {
      port               = 443
      protocol           = "HTTPS"
      certificate_arn    = module.acm-alb-us-east-2.acm_certificate_arn

      forward = {
        target_group_arn = module.alb.target_groups["ecs-app"].arn
        container_name   = "flask-app" # must match the container name in container_definitions
        container_port   = 80
      }
    }
  }

  target_groups = {
    ecs-app = {
      name_prefix       = "hc-"
      protocol          = "HTTP"
      port              = 80
      target_type       = "ip"
      create_attachment = false

      health_check = {
        path    = "/"
        matcher = "200"
      }
    }
  }

  tags = {
    Terraform = "true"
    Environment = "dev"
  }
}

data "aws_ec2_managed_prefix_list" "cloudfront" {
  name = "com.amazonaws.global.cloudfront.origin-facing"
}