variable "aws_region" {
  description = "AWS Region allowed in AWS Academy Learner Lab"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Mandatory Project tag value"
  type        = string
  default     = "terraform-state-locking"
}

variable "owner" {
  description = "Mandatory Owner tag value identifying student group"
  type        = string
  default     = "24110321-24110267"
}

variable "azs" {
  description = "Availability Zones used across VPC, EC2, and ALB"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "iam_instance_profile" {
  description = "Pre-created AWS Academy Learner Lab IAM Instance Profile"
  type        = string
  default     = "LabInstanceProfile"
}

variable "enable_monitoring" {
  description = "Create a CloudWatch dashboard and metric alarms for the active lab environment"
  type        = bool
  default     = true
}
