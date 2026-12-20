module "acm-cdn-us-east-1" {
  source  = "terraform-aws-modules/acm/aws"
  version = "~> 4.0"

  providers = {
    aws = aws.us-east-1
  }

  domain_name = "cdn.${var.domain_name}"
  zone_id     = data.aws_route53_zone.selected.zone_id
  subject_alternative_names = [
    "www.${var.domain_name}",
  ]

  validation_method = "DNS"

  wait_for_validation = true

  tags = {
    Terraform   = "true"
    Environment = "dev"
  }
}

module "acm-alb-us-east-2" {
  source  = "terraform-aws-modules/acm/aws"
  version = "~> 4.0"

  domain_name = "alb.${var.domain_name}"
  zone_id     = data.aws_route53_zone.selected.zone_id

  validation_method = "DNS"

  wait_for_validation = true

  tags = {
    Terraform   = "true"
    Environment = "dev"
  }
}
