variable "origin_bucket_name" {
  description = "Name of the origin S3 bucket."
  type        = string
}

variable "origin_bucket_arn" {
  description = "ARN of the origin S3 bucket."
  type        = string
}

variable "origin_bucket_domain_name" {
  description = "Regional domain name of the origin S3 bucket."
  type        = string
}

variable "logs_bucket_arn" {
  description = "ARN of the logs S3 bucket."
  type        = string
}

variable "domain_name" {
  type = string
}

variable "environment" {
  type = string
}