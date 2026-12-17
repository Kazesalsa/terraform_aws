# Báo cáo tuần 2

- Đề tài: Terraform on AWS Learner Lab: State Management on S3 with DynamoDB Locking
- Lớp: CLCO332779_01UTExMC
- GVHD: ThS. Huỳnh Xuân Phụng
- Thời gian: 12/12/2026 - 18/12/2026
- Thành viên: Phạm Tấn Tài (24110321 - Trưởng nhóm), Trương Anh Kiệt (24110267)
- Repository GitHub: https://github.com/Kazesalsa/terraform_aws
- Thư mục bằng chứng tuần 2: https://github.com/Kazesalsa/terraform_aws/tree/main/evidence/week-2

## 1. Nội dung công việc đã thực hiện trong tuần 2

Trong tuần 2, nhóm đã viết hoàn chỉnh các module Terraform cốt lõi (VPC, EC2, ALB), kết nối hệ thống vào S3 remote state và DynamoDB locking đã dựng ở tuần 1, đồng thời triển khai thử nghiệm trên cả 2 workspace dev và prod tại region us-east-1:

- Xây dựng module mạng (modules/vpc): tạo VPC riêng cho từng môi trường, chia 2 public subnet trên 2 Availability Zone (us-east-1a và us-east-1b) đi qua Internet Gateway để đáp ứng yêu cầu tối thiểu của ALB mà không tốn chi phí NAT Gateway. Thiết lập tách biệt 2 Security Group: alb-sg mở cổng HTTP 80 ra Internet, còn ec2-sg chỉ cho phép lưu lượng HTTP 80 đi từ alb-sg vào EC2.
- Xây dựng module máy chủ (modules/ec2): tự động lấy AMI Amazon Linux 2023 mới nhất, phân bổ 2 máy chủ EC2 vào 2 AZ, gắn sẵn LabInstanceProfile của Learner Lab (không tự tạo IAM mới), dùng ổ EBS gp3 mã hóa (10 GB cho dev, 16 GB cho prod) và bật IMDSv2. Viết script user_data.tftpl tự cài Apache httpd, tạo trang /health cho ALB kiểm tra và trang chủ hiển thị rõ Workspace, Server Name, Instance ID, Instance Type, Availability Zone và Private IP.
- Xây dựng module cân bằng tải (modules/alb): tạo Application Load Balancer hướng ra Internet trải trên 2 AZ, cấu hình Target Group cổng 80 kiểm tra sức khỏe qua đường dẫn /health (HTTP 200) và HTTP Listener cổng 80 phân phối request đều xuống 2 máy EC2.
- Kết nối S3 + DynamoDB Backend và tách Workspace dev / prod (thư mục infra):
  - Cấu hình infra/backend.tf lưu state tập trung trên S3 bucket tf-state-tai (bật mã hóa) và khóa trạng thái qua bảng DynamoDB tf-locks.
  - Thiết lập 2 workspace độc lập trên cùng bộ code: dev (VPC 10.0.0.0/16, 2 máy t3.micro) và prod (VPC 10.1.0.0/16, 2 máy t3.small). State trên S3 tự động tách thành 2 đường dẫn riêng là env:/dev/terraform.tfstate và env:/prod/terraform.tfstate.
  - Gắn tự động đầy đủ 4 tag (Project, Owner, Environment theo tên workspace, ManagedBy) lên toàn bộ tài nguyên qua default_tags.
- Kiểm thử từng thành phần và làm việc nhóm 2 người:
  - Mở DNS của ALB trên trình duyệt và tải lại trang nhiều lần, xác nhận lưu lượng đổi luân phiên giữa máy chủ ở us-east-1a và us-east-1b trên cả môi trường dev và prod.
  - Kiểm thử đồng bộ state và khóa đồng thời: khi phiên thứ nhất đang giữ phiên terraform apply, bảng DynamoDB tf-locks sinh bản ghi LockID; phiên thứ hai chạy terraform plan/apply cùng lúc trên cùng workspace lập tức bị chặn với lỗi Error acquiring the state lock.
  - Cuối buổi thực hành, nhóm chạy terraform destroy cho cả prod và dev để dọn sạch EC2/ALB/VPC tránh tiêu tốn credit Learner Lab, giữ lại S3 tf-state-tai và DynamoDB tf-locks cho tuần 3.

## 2. Công việc và số giờ của từng thành viên

| Thành viên | MSSV | Vai trò | Công việc thực hiện trong tuần 2 | Số giờ |
| :--- | :--- | :--- | :--- | :---: |
| Phạm Tấn Tài | 24110321 | Trưởng nhóm | Viết code modules/vpc (VPC, 2 public subnet, IGW, route table, ALB/EC2 security groups) và modules/alb (ALB, target group, listener, health check) (3.5h); cấu hình infra/backend.tf nối vào S3 tf-state-tai + DynamoDB tf-locks và thiết lập biến theo workspace dev/prod (2h); chạy triển khai thực tế dev/prod trên AWS Learner Lab, phối hợp test khóa DynamoDB đồng thời và chạy destroy dọn tài nguyên (2.5h); tổng hợp log, ảnh bằng chứng vào evidence/week-2 và viết báo cáo tuần 2 (1.5h) | 9.5 giờ |
| Trương Anh Kiệt | 24110267 | Thành viên | Viết code modules/ec2 (tra cứu AMI AL2023, gắn LabInstanceProfile, cấu hình EBS gp3, IMDSv2) và viết template user_data.tftpl cài httpd lấy metadata hiển thị Workspace/Instance ID/AZ (3.5h); kiểm thử độc lập module EC2 kết hợp ALB, xác nhận health check /health và cân bằng tải giữa us-east-1a với us-east-1b (2.5h); phối hợp chạy phiên Terraform thứ 2 trên cùng remote state để kiểm chứng đồng bộ state và chụp minh chứng lỗi khóa Error acquiring the state lock + bản ghi LockID trên DynamoDB (3h) | 9 giờ |

## 3. Danh sách commit trong tuần 2 trên GitHub

Repo chính: https://github.com/Kazesalsa/terraform_aws

- [3e53496](https://github.com/Kazesalsa/terraform_aws/commit/3e53496) (13/12/2026) - implement vpc module with public subnets and security groups
- [8ce8c4b](https://github.com/Kazesalsa/terraform_aws/commit/8ce8c4b) (14/12/2026) - implement ec2 module with al2023 ami and user data
- [e38a92f](https://github.com/Kazesalsa/terraform_aws/commit/e38a92f) (15/12/2026) - implement alb module with target group and health check
- [de818b1](https://github.com/Kazesalsa/terraform_aws/commit/de818b1) (16/12/2026) - configure infra s3 backend and dev prod workspaces
- [d3ef254](https://github.com/Kazesalsa/terraform_aws/commit/d3ef254) (17/12/2026) - add week 2 test scripts and update readme

## 4. Bằng chứng triển khai tuần 2 (evidence/week-2/)

Toàn bộ ảnh chụp và log đều hiển thị rõ Account ID, Region (us-east-1) và thời gian thực hiện:

- Thư mục tổng hợp: https://github.com/Kazesalsa/terraform_aws/tree/main/evidence/week-2
- Log triển khai dev/prod, kiểm tra ALB cân bằng tải 2 AZ và file state trên S3: [week2_deploy_verify.log](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-2/week2_deploy_verify.log)
- Log kiểm thử xung đột khóa đồng thời trên DynamoDB (tf-locks): [dynamodb_lock_test.log](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-2/dynamodb_lock_test.log)
- Log dọn dẹp hạ tầng cuối phiên (terraform destroy): [week2_destroy.log](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-2/week2_destroy.log)
- Ảnh S3 bucket tf-state-tai lưu tách biệt state của 2 workspace dev và prod: [01_s3_workspaces_state.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-2/01_s3_workspaces_state.png)
- Ảnh AWS Console các máy EC2 và ALB đang chạy Healthy trên 2 AZ: [02_ec2_alb_console.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-2/02_ec2_alb_console.png)
- Ảnh trình duyệt mở DNS của ALB phản hồi từ máy chủ tại us-east-1a: [03_alb_browser_az1a.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-2/03_alb_browser_az1a.png)
- Ảnh trình duyệt F5 cùng DNS của ALB chuyển sang máy chủ tại us-east-1b: [04_alb_browser_az1b.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-2/04_alb_browser_az1b.png)
- Ảnh bảng DynamoDB tf-locks đang giữ bản ghi khóa LockID: [05_dynamodb_active_lock.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-2/05_dynamodb_active_lock.png)
- Ảnh terminal phiên thứ 2 bị chặn với lỗi Error acquiring the state lock: [06_cli_lock_blocked.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-2/06_cli_lock_blocked.png)
- Ảnh terminal chạy terraform destroy dọn sạch tài nguyên cuối buổi: [07_cli_destroy_cleanup.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-2/07_cli_destroy_cleanup.png)

## 5. Kế hoạch tuần 3 (19/12 - 25/12/2026)

- Bổ sung module giám sát Amazon CloudWatch (modules/monitoring): tạo CloudWatch Alarms theo dõi CPUUtilization của EC2, UnHealthyHostCount và lỗi HTTP 5XX của ALB kèm CloudWatch Dashboard.
- Rà soát và gia cố bảo mật (Security): kiểm tra chặt các rule Security Group, mã hóa EBS/S3, kiểm thử S3 State Versioning (khôi phục phiên bản state cũ), Drift Detection (sửa tay trên Console rồi chạy terraform plan phát hiện sai lệch) và thao tác xử lý kẹt khóa (terraform force-unlock).
- Thiết lập tự động hóa kiểm tra mã nguồn IaC với GitHub Actions (tự động chạy terraform fmt -check và terraform validate mỗi khi push hoặc tạo pull request).
