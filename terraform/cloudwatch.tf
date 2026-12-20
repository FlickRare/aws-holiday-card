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
            [
              "AWS/CloudFront",
              "Requests",
              "Region",
              "Global",
              "DistributionID",
              "EJMXN9RBJXNO9"
            ],
            [
              ".",
              "BytesDownloaded",
              "Region",
              "Global",
              "DistributionID",
              "EJMXN9RBJXNO9"
            ],
            [
              ".",
              "4xxErrorRate",
              "Region",
              "Global",
              "DistributionID",
              "EJMXN9RBJXNO9"
            ],
            [
              ".",
              "5xxErrorRate",
              "Region",
              "Global",
              "DistributionID",
              "EJMXN9RBJXNO9"
            ]
          ]
          period = 2880
          stat   = "Average"
          region = "us-east-1"
          title  = "CloudFront"
          view   = "timeSeries"
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 24
        height = 6

        properties = {
          metrics = [
            [
              "AWS/WAFV2",
              "AllowedRequests",
              "Region",
              "us-east-2",
              "WebACLArn",
              "${aws_wafv2_web_acl.holiday-card.arn}"
            ],
            [
              ".",
              "BlockedRequests",
              "Region",
              "us-east-2",
              "WebACLArn",
              "${aws_wafv2_web_acl.holiday-card.arn}"
            ]
          ]
          period = 2880
          stat   = "Average"
          region = "us-east-1"
          title  = "WAFv2 Web ACL"
          view   = "timeSeries"
        }
      },
    ]
  })
}
