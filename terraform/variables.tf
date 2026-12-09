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

variable "project_name" {
  description = "Shared name for all project resources."
  type        = string
  default     = "cloud-resume"
}

variable "tags" {
  description = "Common tags to be applied to all resources."
  type        = map(string)
  default = {
    Project   = "Cloud Resume Challenge"
    ManagedBy = "Terraform"
  }
}

variable "origin_bucket_name" {
  description = "Name of the S3 bucket storing Cloudfront origin files."
  type        = string
  default     = "origin"
}

variable "access_logs_bucket_name" {
  description = "Name of the S3 bucket storing Cloudfront access logs."
  type        = string
  default     = "access-logs"
}