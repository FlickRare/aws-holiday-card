resource "aws_s3_bucket" "static-media" {
  bucket = var.static_media_s3

  tags = {
    Name        = "static-media"
    Environment = "Dev"
    Terraform = "true"
  }
}


resource "aws_s3_bucket_public_access_block" "static-media" {
  bucket = aws_s3_bucket.static-media.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_object" "holiday-card" {
  bucket = aws_s3_bucket.static-media.id
  key    = "/photos/holiday-card"
  source = "static-media/the_hightower_family_1.png"
  etag = filemd5("static-media/the_hightower_family_1.png")
  tags = {
  Name        = "static-media"
  Environment = "Dev"
  Terraform = "true"
  }
}

# resource "aws_s3_bucket_policy" "holiday-card-bucket-policy" {
#   bucket = aws_s3_bucket.static-media.id

#   policy = jsonencode({
#     Statement = [
#       {
#         Sid      = "AllowCloudFrontServicePrincipalReadOnly"
#         Effect   = "Allow"
#         Action   = "s3:GetObject"
#         Resource = "${aws_s3_bucket.website_bucket.arn}/*"
#         Principal = {
#           Service = "cloudfront.amazonaws.com"
#         }
#         Condition = {
#           StringEquals = {
#             "AWS:SourceArn" = aws_cloudfront_distribution.cloudfront_distribution.arn
#           }
#         }
#       }
#     ]
#   })
# }

data "aws_iam_policy_document" "holiday-card-bucket-policy" {
  statement {
    sid = "AllowCloudFrontServicePrincipalReadOnly"
    actions = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.static-media.arn}/${var.holiday_card_file}"]
    principals {
      type        = "AWS"
      identifiers = ["cloudfront.amazonaws.com"]
    }
  }
}
