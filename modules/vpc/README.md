# Module: VPC

Khởi tạo hạ tầng mạng cho từng workspace (`dev` / `prod`):
- **VPC** bật DNS hostnames & DNS support (`10.0.0.0/16` cho `dev`, `10.1.0.0/16` cho `prod`).
- **2 Public Subnets** trải trên 2 Availability Zones (`us-east-1a`, `us-east-1b`) đáp ứng yêu cầu tối thiểu của ALB, không dùng NAT Gateway để tiết kiệm chi phí AWS Learner Lab.
- **Internet Gateway** và **Public Route Table** (`0.0.0.0/0 -> IGW`).
- **Security Groups:**
  - `alb-sg`: Mở cổng HTTP `80` từ Internet (`0.0.0.0/0`).
  - `ec2-sg`: Chỉ cho phép cổng HTTP `80` đi từ `alb-sg` (chặn truy cập trực tiếp từ ngoài vào EC2).
