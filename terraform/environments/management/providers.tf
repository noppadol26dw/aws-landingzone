terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = var.tags
  }
}

# IAM Identity Center (SSO) and Identity Store APIs are regional. Use this provider when Identity Center was enabled in a different region (e.g. ap-southeast-1).
provider "aws" {
  alias  = "identity_center"
  region = coalesce(var.identity_center_region != "" ? var.identity_center_region : null, var.aws_region)

  default_tags {
    tags = var.tags
  }
}
