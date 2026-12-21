resource "aws_cloudwatch_dashboard" "lab" {
  count = var.enable_monitoring ? 1 : 0

  dashboard_name = "${local.name_prefix}-monitoring"
  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 24
        height = 6
        properties = {
          title   = "EC2 CPU utilization"
          region  = var.aws_region
          period  = 300
          stat    = "Average"
          metrics = [for id in module.ec2.instance_ids : ["AWS/EC2", "CPUUtilization", "InstanceId", id]]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6
        properties = {
          title   = "ALB requests"
          region  = var.aws_region
          period  = 60
          stat    = "Sum"
          metrics = [["AWS/ApplicationELB", "RequestCount", "LoadBalancer", module.alb.alb_arn_suffix]]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 6
        width  = 12
        height = 6
        properties = {
          title   = "ALB healthy targets"
          region  = var.aws_region
          period  = 60
          stat    = "Minimum"
          metrics = [["AWS/ApplicationELB", "HealthyHostCount", "TargetGroup", module.alb.target_group_arn_suffix, "LoadBalancer", module.alb.alb_arn_suffix]]
        }
      }
    ]
  })
}
