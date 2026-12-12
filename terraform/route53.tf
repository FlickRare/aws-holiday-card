data "aws_route53_zone" "selected" {
  name         = var.domain_name
  private_zone = false
}

resource "aws_route53_record" "www" {
  zone_id = data.aws_route53_zone.selected.zone_id
  name    = "www.${data.aws_route53_zone.selected.name}"
  type    = "A"
  alias {
    name = aws_cloudfront_distribution.holiday_card_cdn.domain_name
    zone_id = aws_cloudfront_distribution.holiday_card_cdn.hosted_zone_id
    evaluate_target_health = false
  }
}

module "acm" {
  source  = "terraform-aws-modules/acm/aws"
  version = "~> 4.0"

  providers = {
   aws = aws.us-east-1
  }

  domain_name  = var.domain_name
  zone_id      = data.aws_route53_zone.selected.zone_id

  validation_method = "DNS"

  subject_alternative_names = [
    "*.${var.domain_name}",
    "cdn.${var.domain_name}",
    "*.cdn.${var.domain_name}"
  ]

  wait_for_validation = true

  tags = {
    Terraform = "true"
    Environment = "dev"
  }
}