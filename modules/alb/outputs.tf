output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = aws_lb.this.arn
}

output "alb_dns_name" {
  description = "Public DNS name of the Application Load Balancer"
  value       = aws_lb.this.dns_name
}

output "alb_url" {
  description = "HTTP URL of the Application Load Balancer"
  value       = "http://${aws_lb.this.dns_name}"
}

output "target_group_arn" {
  description = "ARN of the ALB HTTP Target Group"
  value       = aws_lb_target_group.this.arn
}

output "alb_arn_suffix" {
  description = "LoadBalancer dimension for CloudWatch ALB metrics"
  value       = aws_lb.this.arn_suffix
}

output "target_group_arn_suffix" {
  description = "TargetGroup dimension for CloudWatch ALB metrics"
  value       = aws_lb_target_group.this.arn_suffix
}
