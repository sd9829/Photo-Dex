# route 53 setup. allows the app to be deployed to an actual domain name.
# currently has implementation for a "apex" route (domain-name.net) and a www route (www.domain-name.net).
# both are established in this file using the domain declared in the variables terraform file,
# and are routed to the cloudfront url.

# route 53 is ONLY enabled when both the domain and hosted zone variables are set.
# otherwise, these modules are disabled.

# the certification MUST be in us-east-1 because of cloudfront.

provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

provider "aws" {
  alias      = "shared_dns"
  region     = var.aws_region
  access_key = var.shared_dns_aws_access_key_id
  secret_key = var.shared_dns_aws_secret_access_key
}

data "aws_route53_zone" "frontend" {
  # route53 stuff is not deployed if custom domain is not enabled.
  provider     = aws.shared_dns
  count        = local.custom_frontend_enabled ? 1 : 0
  name         = local.route53_zone_name_normalized
  private_zone = false
}

resource "aws_acm_certificate" "frontend" {
  count    = local.custom_frontend_enabled ? 1 : 0
  provider = aws.us_east_1

  # CloudFront certificate requested in us-east-1
  domain_name               = local.frontend_custom_domain_hostname
  # www uses same certificate so they both serve cloudfront
  subject_alternative_names = [local.frontend_www_domain_hostname]
  validation_method         = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "frontend_certificate_validation" {
  provider = aws.shared_dns

  for_each = local.custom_frontend_enabled ? {
    for option in aws_acm_certificate.frontend[0].domain_validation_options :
    option.domain_name => {
      name   = option.resource_record_name
      record = option.resource_record_value
      type   = option.resource_record_type
    }
  } : {}

  # ACM validation records. is necessary for AWS to provide certificates
  allow_overwrite = true
  zone_id = data.aws_route53_zone.frontend[0].zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = 60
  records = [each.value.record]
}

resource "aws_acm_certificate_validation" "frontend" {
  count    = local.custom_frontend_enabled ? 1 : 0
  provider = aws.us_east_1

  # ensures that the certificate is ready for cloudfront
  certificate_arn         = aws_acm_certificate.frontend[0].arn
  validation_record_fqdns = [for record in aws_route53_record.frontend_certificate_validation : record.fqdn]
}

resource "aws_route53_record" "frontend_alias" {
  provider = aws.shared_dns
  count    = local.custom_frontend_enabled ? 1 : 0

  # apex domain is hooked up to cloudfront
  zone_id = data.aws_route53_zone.frontend[0].zone_id
  name    = local.frontend_custom_domain_hostname
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.site.domain_name
    zone_id                = aws_cloudfront_distribution.site.hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "frontend_www_alias" {
  provider = aws.shared_dns
  count    = local.custom_frontend_enabled ? 1 : 0

  # www uses same cloudfront distribution as apex domain
  zone_id = data.aws_route53_zone.frontend[0].zone_id
  name    = local.frontend_www_domain_hostname
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.site.domain_name
    zone_id                = aws_cloudfront_distribution.site.hosted_zone_id
    evaluate_target_health = false
  }
}
