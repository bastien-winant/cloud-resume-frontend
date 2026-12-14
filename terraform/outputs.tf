output "distribution_domain_name" {
  description = "Cloudfront Distribution domain name."
  value       = module.distribution.url
}