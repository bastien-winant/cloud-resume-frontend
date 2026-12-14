resource "aws_route53domains_domain" "domain" {
  domain_name = var.domain_name
  admin_contact {}
  registrant_contact {}
  tech_contact {}
  transfer_lock = var.environment == "prod"
  auto_renew    = var.environment == "prod"
}

import {
  to = aws_route53domains_domain.domain
  id = var.domain_name
}

resource "aws_acm_certificate" "certificate" {
  region                    = "us-east-1"
  domain_name               = var.domain_name
  subject_alternative_names = ["www.${var.domain_name}"]
  validation_method         = "DNS"
  key_algorithm             = "RSA_2048"
}

resource "aws_route53_zone" "hosted_zone" {
  name          = var.domain_name
  force_destroy = var.environment != "prod"
}

resource "aws_route53_record" "A" {
  for_each = var.distribution_aliases
  zone_id  = aws_route53_zone.hosted_zone.zone_id
  name     = each.value
  type     = "A"

  alias {
    name                   = var.distribution_domain_name
    zone_id                = var.distribution_hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "AAAA" {
  for_each = var.distribution_aliases
  zone_id  = aws_route53_zone.hosted_zone.zone_id
  name     = each.value
  type     = "AAAA"

  alias {
    name                   = var.distribution_domain_name
    zone_id                = var.distribution_hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "CNAME" {
  for_each = {
    for dvo in aws_acm_certificate.certificate.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 300
  type            = each.value.type
  zone_id         = aws_route53_zone.hosted_zone.zone_id
}

resource "aws_acm_certificate_validation" "certificate_validation" {
  certificate_arn         = aws_acm_certificate.certificate.arn
  validation_record_fqdns = [for record in aws_route53_record.CNAME : record.fqdn]
}