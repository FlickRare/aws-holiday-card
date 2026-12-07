resource "aws_s3_bucket" "static-media" {
  bucket_prefix = "static-media"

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

