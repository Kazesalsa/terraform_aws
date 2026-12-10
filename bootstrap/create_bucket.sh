#!/usr/bin/env bash
# Creates and tags the S3 remote state bucket via AWS CLI.
# Why: AWS Academy Learner Lab applies an Organization SCP that explicitly denies
# s3:GetBucketObjectLockConfiguration, which Terraform's aws_s3_bucket resource
# queries during post-create Read. Creating the base bucket via AWS CLI and
# managing Versioning, Encryption, Public Access Block, and DynamoDB in Terraform
# cleanly satisfies Learner Lab guardrails.

set -euo pipefail

BUCKET_NAME="${1:-tf-state-tai}"
REGION="${2:-us-east-1}"

if aws s3api head-bucket --bucket "$BUCKET_NAME" 2>/dev/null; then
  echo "S3 bucket '$BUCKET_NAME' already exists."
else
  echo "Creating S3 bucket '$BUCKET_NAME' in region '$REGION'..."
  if [ "$REGION" = "us-east-1" ]; then
    aws s3api create-bucket --bucket "$BUCKET_NAME" --region "$REGION"
  else
    aws s3api create-bucket --bucket "$BUCKET_NAME" --region "$REGION" \
      --create-bucket-configuration "LocationConstraint=$REGION"
  fi
fi

echo "Applying mandatory tags (Project, Owner) to '$BUCKET_NAME'..."
aws s3api put-bucket-tagging --bucket "$BUCKET_NAME" \
  --tagging 'TagSet=[{Key=Project,Value=terraform-state-locking},{Key=Owner,Value=24110321-24110267},{Key=Environment,Value=bootstrap},{Key=ManagedBy,Value=Terraform}]'

echo "Done! Verify tags:"
aws s3api get-bucket-tagging --bucket "$BUCKET_NAME"
