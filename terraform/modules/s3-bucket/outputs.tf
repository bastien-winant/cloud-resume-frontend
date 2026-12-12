output "name" {
  description = "Name of the S3 bucket"
  value       = aws_s3_bucket.bucket.id
}

output "arn" {
  description = "ARN of the S3 bucket."
  value       = aws_s3_bucket.bucket.arn
}

output "domain_name" {
  description = "Regional domain name of the S3 bucket."
  value       = aws_s3_bucket.bucket.bucket_regional_domain_name
}