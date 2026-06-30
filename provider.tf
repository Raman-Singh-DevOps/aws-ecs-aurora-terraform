provider "aws" {
  region = var.aws_region

  # Tags applied to every taggable resource in the stack, so everything
  # created by this configuration is easy to find and attribute.
  default_tags {
    tags = {
      Project   = "aws-ecs-aurora-terraform"
      ManagedBy = "Terraform"
    }
  }
}
