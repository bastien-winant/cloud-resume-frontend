terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

provider "aws" {
  profile = var.environment
  region  = var.aws_region

  default_tags {
    tags = var.tags
  }
}

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

module "origin_bucket" {
  source = "./modules/s3-bucket"

  bucket_name = var.origin_bucket
  environment = var.environment
}

module "logs_bucket" {
  source = "./modules/s3-bucket"

  bucket_name = var.logs_bucket
  environment = var.environment
}

module "distribution" {
  source = "./modules/distribution"

  origin_bucket_name        = module.origin_bucket.name
  origin_bucket_arn         = module.origin_bucket.arn
  origin_bucket_domain_name = module.origin_bucket.domain_name
  logs_bucket_arn           = module.logs_bucket.arn
}

resource "aws_s3_object" "index_file" {
  key    = "index.html"
  bucket = module.origin_bucket.name
  source = "${path.root}/../src/index.html"
  etag   = filemd5("${path.root}/../src/index.html")
  content_type = "text/html"
}

resource "aws_s3_object" "error_file" {
  key    = "error.html"
  bucket = module.origin_bucket.name
  source = "${path.root}/../src/error.html"
  etag   = filemd5("${path.root}/../src/error.html")
  content_type = "text/html"
}