terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }

  backend "s3" {
    bucket       = "cloud-resume-terraform-backend-779518747346-eu-central-1-an"
    key          = "frontend/dev/terraform.tfstate"
    region       = "eu-central-1"
    use_lockfile = true
    profile      = "dev"
  }
}