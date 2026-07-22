terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # backend "s3" {
  #   bucket = "my-terraform-state-bucket"
  #   key    = "terraform-secure-aws/terraform.tfstate"
  #   region = "us-east-1"
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = var.environment
      ManagedBy   = "terraform"
      Project     = "terraform-secure-aws"
    }
  }
}

module "networking" {
  source = "./modules/networking"

  environment       = var.environment
  vpc_cidr          = var.vpc_cidr
  allowed_admin_ips = var.allowed_admin_ips
}

module "security" {
  source = "./modules/security"

  environment = var.environment
}

module "monitoring" {
  source = "./modules/monitoring"

  environment       = var.environment
  enable_guardduty  = var.enable_guardduty
  enable_cloudtrail = var.enable_cloudtrail
  kms_key_id        = module.security.kms_key_id
  kms_key_arn       = module.security.kms_key_arn
}
