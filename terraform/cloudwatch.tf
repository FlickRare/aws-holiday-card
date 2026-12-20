resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "holiday-card"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 24
        height = 6

        properties = {
          metrics = [
            ["AWS/CloudFront", "Requests", "Region", "Global", "DistributionId", "${aws_cloudfront_distribution.holiday_card_cdn.id}"],
            [".", "BytesDownloaded", ".", ".", ".", "."],
            [".", "4xxErrorRate", ".", ".", ".", ".", { stat = "Average" }],
            [".", "5xxErrorRate", ".", ".", ".", ".", { stat = "Average" }]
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
        width  = 24
        height = 6

        properties = {
          metrics = [
            ["AWS/WAFV2", "AllowedRequests", "WebACL", "HolidayCardACL", "Rule", "ALL"],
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
        width  = 24
        height = 6

        properties = {
          metrics = [
            ["AWS/ApplicationELB", "RequestCount", "TargetGroup", module.alb.target_groups["ecs-app"].arn_suffix, "LoadBalancer", module.alb.arn_suffix],
            [".", "BlockedRequests", ".", ".", ".", "."],
            [".", "HealthyHostCount", ".", ".", ".", "."],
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
        width  = 24
        height = 6

        properties = {
          metrics = [
            ["AWS/ECS", "CPUUtilization", "ClusterName", module.ecs.cluster_name, "ServiceName", module.ecs.service_name.holiday-card],
            [".", "RunningTaskCount", ".", ".", ".", "."],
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
