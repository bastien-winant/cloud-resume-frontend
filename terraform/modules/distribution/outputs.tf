output "url" {
  description = "Cloudfront Distribution domain name."
  value       = aws_cloudfront_distribution.s3_distribution.domain_name
}

output "zone_id" {
  description = "Cloudfront Distribution hosted zone ID."
  value       = aws_cloudfront_distribution.s3_distribution.hosted_zone_id
}

output "domain_name" {
  description = "Cloudfront Distribution domain name."
  value       = aws_cloudfront_distribution.s3_distribution.domain_name
}

output "aliases" {
  description = "Cloudfront Distribution aliases."
  value       = aws_cloudfront_distribution.s3_distribution.aliases
}