data "aws_route53_zone" "selected" {
  name         = var.domain_name
  private_zone = false
}

resource "aws_route53_record" "alb" {
  zone_id = data.aws_route53_zone.selected.zone_id
  name    = "alb.${data.aws_route53_zone.selected.name}"
  type    = "A"
  alias {
    name                   = module.alb.dns_name
    zone_id                = module.alb.zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "cdn" {
  zone_id = data.aws_route53_zone.selected.zone_id
  name    = "cdn.${data.aws_route53_zone.selected.name}"
  type    = "A"
  alias {
    name                   = aws_cloudfront_distribution.holiday_card_cdn.domain_name
    zone_id                = aws_cloudfront_distribution.holiday_card_cdn.hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "www" {
  zone_id = data.aws_route53_zone.selected.zone_id
  name    = "www.${data.aws_route53_zone.selected.name}"
  type    = "A"
  alias {
    name                   = aws_cloudfront_distribution.holiday_card_cdn.domain_name
    zone_id                = aws_cloudfront_distribution.holiday_card_cdn.hosted_zone_id
    evaluate_target_health = false
  }
}