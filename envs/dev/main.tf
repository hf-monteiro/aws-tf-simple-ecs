terraform {
  required_version = ">= 1.5"


  backend "s3" {
    bucket  = "example-dev-terraform-state"
    key     = "dev"
    region  = "us-east-1"
    profile = "ExampleNewDevProfile"
  }
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region  = "us-east-1"
  profile = "ExampleNewDevProfile"
}