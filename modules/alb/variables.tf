variable "name_prefix" {
  description = "Prefix used for naming ALB and Target Group (must keep total length <= 32 chars)"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where the Target Group is created"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs across at least 2 Availability Zones for the internet-facing ALB"
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "Security Group ID attached to the Application Load Balancer"
  type        = string
}

variable "target_instance_ids" {
  description = "List of EC2 instance IDs to register with the ALB Target Group"
  type        = list(string)
}
