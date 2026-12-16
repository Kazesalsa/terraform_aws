terraform {
  backend "s3" {
    bucket         = "tf-state-tai"
    key            = "terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "tf-locks"
    encrypt        = true
  }
}
