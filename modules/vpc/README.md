# Module: VPC (Planned for Week 2)

Creates:
- VPC (`dev`: `10.0.0.0/16`, `prod`: `10.1.0.0/16`)
- 2 Public Subnets across 2 Availability Zones (`us-east-1a`, `us-east-1b`)
- Internet Gateway & Public Route Table (`0.0.0.0/0 -> IGW`)
- Security Groups (ALB SG + EC2 SG restricting HTTP :80 from ALB SG only)
