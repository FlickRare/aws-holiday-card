# resource "aws_cloudfront_origin_access_control" "holiday-card" {
#   name                              = "s3-static-media-origin-oac"
#   description                       = "OAC for holiday-card static website"
#   origin_access_control_origin_type = "s3"
#   signing_behavior                  = "always"
#   signing_protocol                  = "sigv4"
# }

resource "aws_cloudfront_distribution" "holiday_card_cdn" {  
  aliases             = ["www.${var.domain_name}","cdn.${var.domain_name}"]
  enabled             = true
  is_ipv6_enabled     = true
  default_root_object = ""

  # origin {
  #   domain_name              = aws_s3_bucket.static-media.bucket_regional_domain_name
  #   origin_id                = "s3-static-media-origin"
  #   origin_access_control_id = aws_cloudfront_origin_access_control.holiday-card.id
  # }

  origin {
    domain_name = "alb.knowyounetworks.com"
    origin_id   = "alb-origin"

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "https-only"  # Always use HTTPS to the ALB
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "alb-origin"
    forwarded_values {
      query_string   = false
      cookies {
        forward      = "none"
      }
    }
    min_ttl                = 0
    default_ttl            = 3600
    max_ttl                = 86400
    compress               = true
    viewer_protocol_policy = "redirect-to-https"
  }

  viewer_certificate {
    acm_certificate_arn = module.acm-cdn-us-east-1.acm_certificate_arn
    ssl_support_method  = "sni-only"
  }
  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  web_acl_id = aws_wafv2_web_acl.holiday-card.arn

  tags = {
    Project     = "Holiday Card"
    Environment = "Dev"
  }
}