variable "aws_region" {
  description = "AWS Region allowed in AWS Academy Learner Lab (us-east-1 or us-west-2)"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project tag value applied to all AWS resources"
  type        = string
  default     = "terraform-state-locking"
}

variable "owner" {
  description = "Owner tag value identifying the student group"
  type        = string
  default     = "24110321-24110267"
}

variable "state_bucket_name" {
  description = "Globally unique S3 bucket name for Terraform remote state"
  type        = string
  default     = "tf-state-tai"
}

variable "lock_table_name" {
  description = "DynamoDB table name for Terraform state locking"
  type        = string
  default     = "tf-locks"
}
