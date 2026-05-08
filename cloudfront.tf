# CloudFront origin access control
resource "aws_cloudfront_origin_access_control" "site" {
  name                              = "oac-${aws_s3_bucket.site.bucket}"
  description                       = "OAC for Photo-Dex static site"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# CloudFront distribution
resource "aws_cloudfront_distribution" "site" {
  enabled             = true
  default_root_object = "index.html"
  comment             = "Photo-Dex static hosting"
  wait_for_deployment = false
  # distribute both apex and www when frontend domain is enabled.
  aliases = local.custom_frontend_enabled ? [local.frontend_custom_domain_hostname, local.frontend_www_domain_hostname] : []

  origin {
    domain_name              = aws_s3_bucket.site.bucket_regional_domain_name
    origin_id                = "s3-site-origin"
    origin_access_control_id = aws_cloudfront_origin_access_control.site.id
  }

  default_cache_behavior {
    target_origin_id       = "s3-site-origin"
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods = ["GET", "HEAD", "OPTIONS"]
    cached_methods  = ["GET", "HEAD", "OPTIONS"]
    compress        = true

    forwarded_values {
      query_string = false
      cookies { forward = "none" }
    }
  }

  custom_error_response {
    error_code            = 403
    response_code         = 200
    response_page_path    = "/index.html"
    error_caching_min_ttl = 0
  }

  custom_error_response {
    error_code            = 404
    response_code         = 200
    response_page_path    = "/index.html"
    error_caching_min_ttl = 0
  }

  restrictions {
    geo_restriction {
      restriction_type = "whitelist"
      locations        = ["US"]
    }
  }

  viewer_certificate {
    # Use default cloudfront certificate when custom domain is not enabled.
    cloudfront_default_certificate = !local.custom_frontend_enabled
    # CloudFront custom aliases require an ACM certificate for us-east-1
    acm_certificate_arn      = local.custom_frontend_enabled ? aws_acm_certificate_validation.frontend[0].certificate_arn : null
    ssl_support_method       = local.custom_frontend_enabled ? "sni-only" : null
    minimum_protocol_version = local.custom_frontend_enabled ? "TLSv1.2_2021" : null
  }
}

# Allow ONLY CloudFront to read from the bucket
data "aws_iam_policy_document" "site_bucket_policy" {
  statement {
    sid       = "AllowCloudFrontReadOnly"
    effect    = "Allow"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.site.arn}/*"]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.site.arn]
    }
  }
}

resource "aws_s3_bucket_policy" "site" {
  bucket = aws_s3_bucket.site.id
  policy = data.aws_iam_policy_document.site_bucket_policy.json
}
