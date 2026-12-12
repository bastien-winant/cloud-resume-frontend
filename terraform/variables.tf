variable "aws_region" {
  description = "AWS region where resources will be created"
  type        = string
  default     = "eu-central-1"
}

variable "environment" {
  type        = string
  description = "Deployment environment name"
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "name_prefix" {
  description = "Shared name prefix for project resources."
  type        = string
  default     = "cloud-resume"
}

variable "cloudwatch_retention_days" {
  description = "Number of days to retain CloudWatch logs"
  type        = number
  default     = 14
}

variable "tags" {
  description = "Common tags to be applied to all resources"
  type        = map(string)
  default = {
    Project   = "Cloud Resume"
    ManagedBy = "Terraform"
  }
}

variable "origin_bucket" {
  description = "Name of the S3 bucket for the Cloudfront Distribution source files."
  type        = string
  default     = "origin"
}

variable "logs_bucket" {
  description = "Name of the S3 bucket for the Cloudfront Distribution access logs."
  type        = string
  default     = "access-logs"
}

variable "domain_name" {
  description = "Cloudfront Distribution domain name."
  type        = string
  default     = "bastien-winant.com"
}