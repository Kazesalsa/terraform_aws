variable "name_prefix" {
  description = "Prefix used for naming EC2 resources (e.g. tf-lab-dev)"
  type        = string
}

variable "environment" {
  description = "Active Terraform workspace / environment name (dev or prod)"
  type        = string
}

variable "instance_count" {
  description = "Number of EC2 web server instances across public subnets"
  type        = number
  default     = 2
}

variable "instance_type" {
  description = "EC2 instance type compliant with AWS Learner Lab (nano to large)"
  type        = string
  default     = "t3.micro"
}

variable "subnet_ids" {
  description = "List of public subnet IDs where EC2 instances will be distributed"
  type        = list(string)
}

variable "ec2_security_group_id" {
  description = "Security Group ID allowing HTTP 80 strictly from ALB"
  type        = string
}

variable "iam_instance_profile" {
  description = "Pre-created AWS Academy Learner Lab IAM Instance Profile name"
  type        = string
  default     = "LabInstanceProfile"
}

variable "root_volume_size" {
  description = "Root gp3 EBS volume size in GB (Learner Lab limit <= 100 GB)"
  type        = number
  default     = 10
}
