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
            ["AWS/CloudFront", "4xxErrorRate", "Region", "Global", "DistributionId", "${aws_cloudfront_distribution.holiday_card_cdn.id}", { id = "m1", visible = false }],
            ["AWS/CloudFront", "5xxErrorRate", "Region", "Global", "DistributionId", "${aws_cloudfront_distribution.holiday_card_cdn.id}", { id = "m2", visible = false }],
            [{ expression = "FILL(m1, 0)", label = "4xxErrorRate", id = "e1" }],
            [{ expression = "FILL(m2, 0)", label = "5xxErrorRate", id = "e2" }]
          ]
          yAxis : {
            left : {
              min : 0,
              max : 100
            }
          }
          period = 300
          stat   = "Average"
          region = "us-east-1"
          title  = "CloudFront Error Rates"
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
            ["AWS/CloudFront", "BytesDownloaded", "Region", "Global", "DistributionId", aws_cloudfront_distribution.holiday_card_cdn.id, { yAxis = "right" }],
          ]
          yAxis : {
            right : {
              min : 0,
            }
          }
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
        y      = 18
        width  = 24
        height = 6

        properties = {
          metrics = [
            ["AWS/WAFV2", "AllowedRequests", "WebACL", "holidary-card-webACL", "Rule", "ALL", { id = "m3", visible = false }],
            ["AWS/WAFV2", "BlockedRequests", "WebACL", "holidary-card-webACL", "Rule", "ALL", { id = "m4", visible = false }],
            [{ expression = "FILL(m3, 0)", label = "AllowedRequests", id = "e1" }],
            [{ expression = "FILL(m4, 0)", label = "BlockedRequests", id = "e2" }]
          ]
          yAxis : {
            left : {
              min : 0
            }
          }
          period = 300
          stat   = "Sum"
          region = "us-east-1"
          title  = "WAFv2 Web ACL Hits"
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
            ["AWS/ApplicationELB", "RequestCount", "TargetGroup", module.alb.target_groups["ecs-app"].arn_suffix, "LoadBalancer", module.alb.arn_suffix]
          ]
          yAxis : {
            left : {
              min : 0
            }
          }
          period = 300
          stat   = "Sum"
          region = "us-east-2"
          title  = "ALB Hits"
          view   = "timeSeries"
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 6
        width  = 12
        height = 6

        properties = {
          metrics = [
            ["AWS/ApplicationELB", "HealthyHostCount", "TargetGroup", module.alb.target_groups["ecs-app"].arn_suffix, "LoadBalancer", module.alb.arn_suffix],
            [".", "UnHealthyHostCount", ".", ".", ".", "."]
          ]
          yAxis : {
            left : {
              min : 0
            }
          }
          period = 300
          stat   = "Average"
          region = "us-east-2"
          title  = "ALB Host Counts"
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
            ["AWS/ECS", "CPUUtilization", "ClusterName", module.ecs.cluster_name, "ServiceName", module.ecs.services.holiday-card.name],
            [".", "MemoryUtilization", ".", ".", ".", "."]
          ]
          yAxis : { left : { min : 0, max : 100 } }
          annotations : {
            horizontal : [
              { "label" : "AutoScaling threshold", "value" : 50, "color" : "#ff9900", "fill" : "above" }
            ]
          }
          period = 300
          stat   = "Average"
          region = "us-east-2"
          title  = "ECS Host Resources"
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
            ["AWS/ECS", "LiveTaskCount", "ClusterName", module.ecs.cluster_name, "ServiceName", module.ecs.services.holiday-card.name]
          ]
          period = 300
          stat   = "Average"
          region = "us-east-2"
          title  = "ECS Task Count"
          view   = "timeSeries"
        }
      }
    ]
  })
}
