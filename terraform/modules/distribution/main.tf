locals {
  s3_origin_id = "cloud-resume-origin-id"
}

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

resource "aws_cloudfront_origin_access_control" "default" {
  name                              = "default-s3-oac"
  description                       = "Default OAC for S3 origin"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

data "aws_iam_policy_document" "origin_bucket_policy_document" {
  statement {
    sid    = "AllowCloudFrontServicePrincipalRead"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    actions   = ["s3:GetObject"]
    resources = ["${var.origin_bucket_arn}/*"]

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.s3_distribution.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }
}

resource "aws_s3_bucket_policy" "origin_bucket_policy" {
  bucket = var.origin_bucket_name
  policy = data.aws_iam_policy_document.origin_bucket_policy_document.json
}

resource "aws_cloudfront_distribution" "s3_distribution" {
  comment = "Cloud Resume front-end Cloudfront distribution"

  origin {
    domain_name              = var.origin_bucket_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.default.id
    origin_id                = local.s3_origin_id
  }

  enabled             = true
  is_ipv6_enabled     = true
  price_class         = "PriceClass_100"
  default_root_object = "index.html"

  # AWS Managed Caching Policy (CachingOptimized)
  default_cache_behavior {
    # Using the CachingOptimized managed policy ID:
    cache_policy_id        = "658327ea-f89d-4fab-a63d-7e88639e58f6"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    target_origin_id       = local.s3_origin_id
    viewer_protocol_policy = "redirect-to-https"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
      locations        = []
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  custom_error_response {
    error_caching_min_ttl = 10
    error_code            = 403
    response_code         = 404
    response_page_path    = "/error/index.html"
  }

  custom_error_response {
    error_caching_min_ttl = 10
    error_code            = 404
    response_code         = 404
    response_page_path    = "/error/index.html"
  }
}

resource "aws_cloudwatch_log_delivery_source" "log_source" {
  region = "us-east-1"

  name         = "cloud-resume-distribution-log-source"
  log_type     = "ACCESS_LOGS"
  resource_arn = aws_cloudfront_distribution.s3_distribution.arn
}

resource "aws_cloudwatch_log_delivery_destination" "log_destination" {
  region = "us-east-1"

  name          = "cloud-resume-distribution-log-destination"
  output_format = "parquet"

  delivery_destination_configuration {
    destination_resource_arn = "${var.logs_bucket_arn}/logs"
  }
}

resource "aws_cloudwatch_log_delivery" "log_delivery" {
  region = "us-east-1"

  delivery_source_name     = aws_cloudwatch_log_delivery_source.log_source.name
  delivery_destination_arn = aws_cloudwatch_log_delivery_destination.log_destination.arn

  record_fields = [
    "timestamp",
    "date",
    "time",
    "x-edge-location",
    "sc-bytes",
    "c-ip",
    "cs(Host)",
    "cs(Referer)",
    "cs(User-Agent)",
    "sc-status",
    "x-edge-result-type",
    "x-edge-request-id",
    "cs-bytes",
    "time-taken",
    "x-forwarded-for",
    "time-to-first-byte",
    "c-country",
    "distributionid"
  ]

  s3_delivery_configuration {
    suffix_path = "/{yyyy}/{MM}/{dd}"
  }

  depends_on = [
    aws_cloudwatch_log_delivery_source.log_source,
    aws_cloudwatch_log_delivery_destination.log_destination
  ]
}