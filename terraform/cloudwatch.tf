resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "holiday-card"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 24
        height = 12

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
            ],
          ]
          period = 2880
          stat   = "Average"
          region = "us-east-1"
          title  = "Requests"
          view   = "singleValue"
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 24
        height = 12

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
              "AWS/CloudFront",
              "BytesDownloaded",
              "Region",
              "Global",
              "DistributionID",
              "EJMXN9RBJXNO9"
            ],
            [
              "AWS/CloudFront",
              "4xxErrorRate",
              "Region",
              "Global",
              "DistributionID",
              "EJMXN9RBJXNO9"
            ],
            [
              "AWS/CloudFront",
              "5xxErrorRate",
              "Region",
              "Global",
              "DistributionID",
              "EJMXN9RBJXNO9"
            ],
          ]
          period = 2880
          stat   = "Average"
          region = "us-east-1"
          title  = "Requests"
          view   = "singleValue"
        }
      },
    ]
  })
}
