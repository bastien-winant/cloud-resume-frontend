terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }

  backend "s3" {
    bucket       = "cloud-resume-terraform-backend-779518747346-eu-central-1-an"
    key          = "dev/terraform.tfstate"
    region       = "eu-central-1"
    use_lockfile = true
    profile      = "dev"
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

  bucket_name = "${var.name_prefix}-${var.origin_bucket}"
  environment = var.environment
}

module "logs_bucket" {
  source = "./modules/s3-bucket"

  bucket_name = "${var.name_prefix}-${var.logs_bucket}"
  environment = var.environment
}

module "distribution" {
  source = "./modules/distribution"

  origin_bucket_name        = module.origin_bucket.name
  origin_bucket_arn         = module.origin_bucket.arn
  origin_bucket_domain_name = module.origin_bucket.domain_name
  logs_bucket_arn           = module.logs_bucket.arn
  domain_name               = var.domain_name
  environment               = var.environment
}