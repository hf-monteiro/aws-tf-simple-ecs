# ECR creation with for_each
locals {
  services = ["service01", "service02", "service03"]
}

resource "aws_ecr_repository" "dev-repos" {
  for_each = toset(local.services)
  name     = "example-${each.value}-dev"
}