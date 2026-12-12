terraform {
  required_version = ">= 1.11"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75" # TODO(P-10): major approved by the platform
    }
  }

  # Partial configuration: the platform workflow sets bucket, key and region (D19, D33).
  backend "s3" {}
}

# The platform adds allowed_account_ids through _platform_override.tf (D19). No alias, no assume_role.
provider "aws" {
  region = "sa-east-1"
  default_tags {
    tags = { app = "minha-app" }
  }
}
