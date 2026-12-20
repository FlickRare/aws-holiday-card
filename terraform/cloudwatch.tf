resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "holiday-card"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6

        properties = {
          metrics = [
            ["AWS/CloudFront", "4xxErrorRate", "Region", "Global", "DistributionId", "${aws_cloudfront_distribution.holiday_card_cdn.id}"],
            [".", "5xxErrorRate", ".", ".", ".", ".", { stat = "Average" }]
          ]
          period = 300
          stat   = "Average"
          region = "us-east-1"
          title  = "CloudFront Hit Rates"
          view   = "timeSeries"
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6

        properties = {
          metrics = [
            ["AWS/CloudFront", "Requests", "Region", "Global", "DistributionId", "${aws_cloudfront_distribution.holiday_card_cdn.id}"],
            [".", "BytesDownloaded", ".", ".", ".", "."],
          ]
          period = 300
          stat   = "Sum"
          region = "us-east-1"
          title  = "CloudFront"
          view   = "timeSeries"
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6

        properties = {
          metrics = [
            ["AWS/WAFV2", "AllowedRequests", "WebACL", "holidary-card-webACL", "Rule", "ALL"],
            [".", "BlockedRequests", ".", ".", ".", "."]
          ]
          period = 300
          stat   = "Sum"
          region = "us-east-1"
          title  = "WAFv2 Web ACL"
          view   = "timeSeries"
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 12
        width  = 12
        height = 6

        properties = {
          metrics = [
            ["AWS/ApplicationELB", "RequestCount", "TargetGroup", module.alb.target_groups["ecs-app"].arn_suffix, "LoadBalancer", module.alb.arn_suffix],
            [".", "BlockedRequests", ".", ".", ".", "."],
          ]
          period = 300
          stat   = "Sum"
          region = "us-east-2"
          title  = "ALB Target Group"
          view   = "timeSeries"
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 12
        width  = 12
        height = 6

        properties = {
          metrics = [
            ["AWS/ApplicationELB", "HealthyHostCount", "TargetGroup", module.alb.target_groups["ecs-app"].arn_suffix, "LoadBalancer", module.alb.arn_suffix],
            [".", "UnHealthyHostCount", ".", ".", ".", "."]
          ]
          period = 300
          stat   = "Sum"
          region = "us-east-2"
          title  = "ALB Target Group"
          view   = "timeSeries"
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 18
        width  = 12
        height = 6

        properties = {
          metrics = [
            ["AWS/ECS", "CPUUtilization", "ClusterName", module.ecs.cluster_name, "ServiceName", module.ecs.services.holiday-card.name],
            [".", "MemoryUtilization", ".", ".", ".", "."]
          ]
          period = 300
          stat   = "Average"
          region = "us-east-2"
          title  = "ALB Target Group"
          view   = "timeSeries"
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 18
        width  = 12
        height = 6

        properties = {
          metrics = [
            ["AWS/ECS", "RunningTaskCount", "ClusterName", module.ecs.cluster_name, "ServiceName", module.ecs.services.holiday-card.name],
            [".", "DesiredTaskCount", ".", ".", ".", "."]
          ]
          period = 300
          stat   = "Average"
          region = "us-east-2"
          title  = "ALB Target Group"
          view   = "timeSeries"
        }
      }
    ]
  })
}
