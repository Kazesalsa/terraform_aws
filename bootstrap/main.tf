# ------------------------------------------------------------------------------
# 1. Amazon S3 Bucket for Terraform Remote State
# Note: AWS Academy Learner Lab's Organization SCP explicitly denies
# `s3:GetBucketObjectLockConfiguration`, which the `aws_s3_bucket` resource
# calls during post-create Read. We create & tag the base bucket via
# `bootstrap/create_bucket.sh` (AWS CLI), reference it with a data source,
# and manage Versioning, Encryption, and Public Access Block via Terraform.
# ------------------------------------------------------------------------------
data "aws_s3_bucket" "terraform_state" {
  bucket = var.state_bucket_name
}

# Enable Versioning to retain full history of terraform.tfstate for rollback
resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = data.aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Enable Server-Side Encryption (SSE-S3 / AES-256) at rest
resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
  bucket = data.aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Block all public access to protect sensitive state data
resource "aws_s3_bucket_public_access_block" "terraform_state" {
  bucket = data.aws_s3_bucket.terraform_state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ------------------------------------------------------------------------------
# 2. Amazon DynamoDB Table for Terraform State Locking
# ------------------------------------------------------------------------------
resource "aws_dynamodb_table" "terraform_locks" {
  name         = var.lock_table_name
  billing_mode = "PAY_PER_REQUEST" # On-demand pricing (~$0 in Learner Lab)
  hash_key     = "LockID"          # Mandatory partition key name required by Terraform

  attribute {
    name = "LockID"
    type = "S"
  }
}
