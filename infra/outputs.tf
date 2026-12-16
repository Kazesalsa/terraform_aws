output "active_workspace" {
  description = "Active Terraform workspace name"
  value       = terraform.workspace
}

output "environment" {
  description = "Resolved deployment environment (dev or prod)"
  value       = local.environment
}

output "vpc_id" {
  description = "VPC ID created for the active workspace"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs across us-east-1a and us-east-1b"
  value       = module.vpc.public_subnet_ids
}

output "ec2_instance_ids" {
  description = "EC2 Web Server instance IDs"
  value       = module.ec2.instance_ids
}

output "ec2_private_ips" {
  description = "Private IPv4 addresses of EC2 Web Servers"
  value       = module.ec2.private_ips
}

output "alb_dns_name" {
  description = "Public DNS name of the Application Load Balancer"
  value       = module.alb.alb_dns_name
}

output "alb_url" {
  description = "HTTP URL to open in browser and test load balancing across AZs"
  value       = module.alb.alb_url
}
