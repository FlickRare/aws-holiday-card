resource "aws_s3_bucket" "static-media" {
  bucket = var.static_media_s3

  tags = {
    Name        = "static-media"
    Environment = "Dev"
    Terraform   = "true"
  }
}

resource "aws_s3_bucket_versioning" "static-media" {
  bucket = aws_s3_bucket.static-media.id
  versioning_configuration {
    status = "Enabled"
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
  bucket       = aws_s3_bucket.static-media.id
  key          = "photos/TheHightowerChristmas2026"
  source       = "../assets/TheHightowerChristmas2026.png"
  etag         = filemd5("../assets/TheHightowerChristmas2026.png")
  content_type = "image/png"
  tags = {
    Name        = "static-media"
    Environment = "Dev"
    Terraform   = "true"
  }
}

resource "aws_s3_object" "santa-photo" {
  bucket       = aws_s3_bucket.static-media.id
  key          = "photos/SantaPhoto2026"
  source       = "../assets/SantaPhoto2026.png"
  etag         = filemd5("../assets/SantaPhoto2026.png")
  content_type = "image/png"
  tags = {
    Name        = "static-media"
    Environment = "Dev"
    Terraform   = "true"
  }
}

resource "aws_s3_bucket_policy" "holiday-card-bucket-policy" {
  bucket = aws_s3_bucket.static-media.id
  policy = data.aws_iam_policy_document.holiday-card-bucket-policy.json
}

data "aws_iam_policy_document" "holiday-card-bucket-policy" {
  statement {
    sid       = "AllowCloudFrontServicePrincipalReadOnly"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.static-media.arn}/*"]
    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.holiday_card_cdn.arn]
    }
  }
}

resource "aws_iam_role_policy" "ecs_s3_access" {
  name = "ecs_s3_access"
  role = aws_iam_role.ecs_s3_access.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = ["s3:GetObject*", "s3:PutObject*", "s3:DeleteObject*"]
        Effect   = "Allow"
        Resource = "${aws_s3_bucket.static-media.arn}/*"
      },
      {
        Action   = ["s3:ListBucket", "s3:GetBucketLocation"]
        Effect   = "Allow"
        Resource = "${aws_s3_bucket.static-media.arn}"
      }
    ]
  })
}


resource "aws_s3files_file_system" "holiday_card_ECS" {
  bucket     = aws_s3_bucket.static-media.arn
  role_arn   = aws_iam_role.ecs_s3_access.arn
  depends_on = [aws_iam_role_policy.ecs_s3_access]
}

resource "aws_s3files_access_point" "holiday_card_ECS" {
  file_system_id = aws_s3files_file_system.holiday_card_ECS.id

  posix_user {
    gid = 1001
    uid = 1001
  }
}

resource "aws_s3files_mount_target" "holiday_card" {
  file_system_id  = aws_s3files_file_system.holiday_card_ECS.id
  count           = length(module.vpc.private_subnets)
  subnet_id       = module.vpc.private_subnets[count.index]
  security_groups = [aws_security_group.s3_files_mount.id]
}

resource "aws_security_group" "s3_files_mount" {
  name        = "s3_files_mount"
  description = "allow s3 file mount for ECS"
  vpc_id      = module.vpc.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "s3_files_mount" {
  security_group_id            = aws_security_group.s3_files_mount.id
  referenced_security_group_id = module.ecs.services["holiday-card"].security_group_id
  from_port                    = 2049
  ip_protocol                  = "tcp"
  to_port                      = 2049
}
