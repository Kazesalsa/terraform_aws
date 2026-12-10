provider "aws" {
  region = var.aws_region

  # Automatically attach mandatory Learner Lab tags to every created resource
  default_tags {
    tags = {
      Project     = var.project_name
      Owner       = var.owner
      Environment = "bootstrap"
      ManagedBy   = "Terraform"
    }
  }
}
