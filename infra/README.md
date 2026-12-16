# Infra Root Stack (`dev` & `prod` Workspaces)

Thư mục chính kết nối vào **Remote State trên Amazon S3 (`tf-state-tai`)** cùng **DynamoDB State Locking (`tf-locks`)**, gọi 3 module:
- `../modules/vpc`
- `../modules/ec2`
- `../modules/alb`

## Cấu hình phân tách theo Workspace

| Tham số | Workspace `dev` | Workspace `prod` |
| :--- | :--- | :--- |
| Đường dẫn State trên S3 | `env:/dev/terraform.tfstate` | `env:/prod/terraform.tfstate` |
| VPC CIDR | `10.0.0.0/16` | `10.1.0.0/16` |
| Public Subnets (`1a`, `1b`) | `10.0.1.0/24`, `10.0.2.0/24` | `10.1.1.0/24`, `10.1.2.0/24` |
| EC2 Instance Type | `2 x t3.micro` (`10 GB gp3`) | `2 x t3.small` (`16 GB gp3`) |

## Quy trình chạy chuẩn

```bash
cd infra
terraform init

# 1. Môi trường dev
terraform workspace select -or-create=true dev
terraform plan
terraform apply

# Kiểm tra cân bằng tải qua ALB
curl -s "$(terraform output -raw alb_url)" | grep -E "Workspace|Instance ID|Availability Zone"

# 2. Môi trường prod
terraform workspace select -or-create=true prod
terraform plan
terraform apply

# 3. Dọn tài nguyên cuối buổi lab (tiết kiệm chi phí Learner Lab)
terraform workspace select prod && terraform destroy
terraform workspace select dev && terraform destroy
```
