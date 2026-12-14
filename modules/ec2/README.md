# Module: EC2

Khởi tạo cụm máy chủ web phân bổ đều qua các Availability Zones:
- Tự động tra cứu AMI **Amazon Linux 2023 (`x86_64`)** mới nhất tại `us-east-1`.
- Cấu hình theo workspace: `t3.micro` (`10 GB gp3`) cho `dev`, `t3.small` (`16 GB gp3`) cho `prod` (tuân thủ giới hạn Learner Lab: `nano`–`large`, EBS `gp3 <= 100 GB`).
- Gắn sẵn **`LabInstanceProfile`** của AWS Academy Learner Lab (không tự tạo IAM Role mới).
- Bật **IMDSv2 (`http_tokens = "required"`)** và chạy `user_data.tftpl` cài Apache (`httpd`), cung cấp endpoint `/health` cho ALB và trang chủ hiển thị **Workspace, Instance ID, Instance Type, Availability Zone, Private IP**.
