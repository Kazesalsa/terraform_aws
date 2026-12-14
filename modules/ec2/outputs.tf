output "instance_ids" {
  description = "List of launched EC2 instance IDs"
  value       = aws_instance.web[*].id
}

output "private_ips" {
  description = "List of private IPv4 addresses of EC2 instances"
  value       = aws_instance.web[*].private_ip
}

output "public_ips" {
  description = "List of public IPv4 addresses of EC2 instances"
  value       = aws_instance.web[*].public_ip
}

output "ami_id" {
  description = "Resolved Amazon Linux 2023 AMI ID"
  value       = data.aws_ami.al2023.id
}
