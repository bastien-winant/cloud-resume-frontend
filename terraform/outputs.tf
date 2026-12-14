output "distribution_domain_name" {
  description = "Cloudfront Distribution domain name."
  value       = module.distribution.url
}

output "domain_validation_options" {
  value = module.domain.domain_validation_options
}