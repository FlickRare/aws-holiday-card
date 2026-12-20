resource "aws_wafv2_web_acl" "holiday-card" {
  name     = "holidary-card-webACL"
  scope    = "CLOUDFRONT"
  provider = aws.us-east-1

  default_action {
    allow {}
  }

  # Remove inline rule block - it's now managed separately

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "HolidayCardACL"
    sampled_requests_enabled   = true
  }

  # Prevent Terraform from managing inline rules
  lifecycle {
    ignore_changes = [rule]
  }
}

# Separate rule resource with identical configuration
resource "aws_wafv2_web_acl_rule" "RateLimit" {
  name        = "RateLimit" # Must match existing rule name
  priority    = 1
  web_acl_arn = aws_wafv2_web_acl.holiday-card.arn
  provider    = aws.us-east-1

  action {
    block {}
  }

  statement {
    rate_based_statement {
      limit              = 200
      aggregate_key_type = "IP"
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "RateLimit"
    sampled_requests_enabled   = true
  }
}

resource "aws_wafv2_web_acl_rule" "ipReputationBlock" {
  name        = "ipReputationBlock"
  priority    = 2
  web_acl_arn = aws_wafv2_web_acl.holiday-card.arn
  provider    = aws.us-east-1

  override_action {
    none {}
  }

  statement {
    managed_rule_group_statement {
      name        = "AWSManagedRulesAmazonIpReputationList"
      vendor_name = "AWS"
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "ipReputationBlock"
    sampled_requests_enabled   = true
  }
}
