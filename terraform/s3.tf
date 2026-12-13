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
  key    = var.holiday_card_file
  source = "static-media/the_hightower_family_1.png"
  etag = filemd5("static-media/the_hightower_family_1.png")
  content_type = "image/png"
  tags = {
    Name        = "static-media"
    Environment = "Dev"
    Terraform = "true"
  }
}

 resource "aws_s3_bucket_policy" "holiday-card-bucket-policy" {
   bucket = aws_s3_bucket.static-media.id
   policy = data.aws_iam_policy_document.holiday-card-bucket-policy.json
}

data "aws_iam_policy_document" "holiday-card-bucket-policy" {
  statement {
    sid = "AllowCloudFrontServicePrincipalReadOnly"
    actions = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.static-media.arn}/*"]
    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }
    condition {
      test = "StringEquals"
      variable = "AWS:SourceArn"
      values = [aws_cloudfront_distribution.holiday_card_cdn.arn]
    }
  }
}
