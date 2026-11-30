# ACM certificate for CloudFront (must be in us-east-1)
resource "aws_acm_certificate" "cloudfront" {
  provider                  = aws.us_east_1
  domain_name               = var.app_domain_name
  subject_alternative_names = var.app_additional_domain_names
  validation_method         = "DNS"
  key_algorithm             = "EC_prime256v1"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_acm_certificate_validation" "cloudfront" {
  provider        = aws.us_east_1
  certificate_arn = aws_acm_certificate.cloudfront.arn

  validation_record_fqdns = [for record in cloudflare_dns_record.cloudfront_validation : record.name]
}

resource "cloudflare_dns_record" "cloudfront_validation" {
  for_each = {
    for dvo in aws_acm_certificate.cloudfront.domain_validation_options : dvo.domain_name => {
      name  = trimsuffix(dvo.resource_record_name, ".")
      type  = dvo.resource_record_type
      value = trimsuffix(dvo.resource_record_value, ".")
    } if local.cloudflare_zone_of[dvo.domain_name] != null
  }

  zone_id = data.cloudflare_zone.managed[local.cloudflare_zone_of[each.key]].id
  name    = each.value.name
  type    = each.value.type
  content = each.value.value
  ttl     = 300
  proxied = false
}

resource "aws_acm_certificate" "mapshots" {
  provider                  = aws.us_east_1
  domain_name               = var.maps_domain_name
  subject_alternative_names = var.maps_additional_domain_names
  validation_method         = "DNS"
  key_algorithm             = "EC_prime256v1"

  lifecycle {
    create_before_destroy = true
  }
}

resource "cloudflare_dns_record" "mapshots_validation" {
  for_each = {
    for dvo in aws_acm_certificate.mapshots.domain_validation_options : dvo.domain_name => {
      name  = trimsuffix(dvo.resource_record_name, ".")
      type  = dvo.resource_record_type
      value = trimsuffix(dvo.resource_record_value, ".")
    } if local.cloudflare_zone_of[dvo.domain_name] != null
  }

  zone_id = data.cloudflare_zone.managed[local.cloudflare_zone_of[each.key]].id
  name    = each.value.name
  type    = each.value.type
  content = each.value.value
  ttl     = 300
  proxied = false
}

resource "aws_acm_certificate_validation" "mapshots" {
  provider        = aws.us_east_1
  certificate_arn = aws_acm_certificate.mapshots.arn

  validation_record_fqdns = [for record in cloudflare_dns_record.mapshots_validation : record.name]
}
