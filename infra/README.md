# Infra Root Stack (Planned for Week 2)

Connects to the S3 + DynamoDB remote backend created by `bootstrap/` and instantiates:
- `modules/vpc`
- `modules/ec2`
- `modules/alb`
- CloudWatch monitoring (Week 3)

Supports isolated `dev` and `prod` environments via `terraform workspace`.
