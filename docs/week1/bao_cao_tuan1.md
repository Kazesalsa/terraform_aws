# Báo cáo tuần 1

- Đề tài: Terraform on AWS Learner Lab: State Management on S3 with DynamoDB Locking
- Lớp: CLCO332779_01UTExMC
- GVHD: ThS. Huỳnh Xuân Phụng
- Thời gian: 04/12/2026 - 11/12/2026
- Thành viên: Phạm Tấn Tài (24110321 - Trưởng nhóm), Trương Anh Kiệt (24110267)
- Repository GitHub: https://github.com/Kazesalsa/terraform_aws
- Thư mục bằng chứng tuần 1: https://github.com/Kazesalsa/terraform_aws/tree/main/evidence/week-1

## 1. Nội dung công việc đã thực hiện trong tuần 1

Trong tuần 1, nhóm đã tìm hiểu dịch vụ AWS liên quan, chốt kiến trúc hệ thống và triển khai phần nền tảng lưu state trên AWS Academy Learner Lab (Account ID 291512152185, region us-east-1):

- Tìm hiểu cách hoạt động của S3 remote backend (versioning, mã hóa SSE-S3 AES-256, chặn public access), bảng khóa DynamoDB dùng khóa chính LockID (chế độ PAY_PER_REQUEST), cùng các dịch vụ sẽ dùng ở tuần 2 gồm VPC (2 AZ), EC2, ALB và AWS CloudShell.
- Kiểm tra giới hạn AWS Learner Lab: dùng duy nhất region us-east-1, dùng sẵn LabRole và LabInstanceProfile (không tạo IAM user/role mới), cập nhật credentials tạm theo từng phiên 4 giờ và cấu hình .gitignore để không đẩy file state hay credentials lên Git.
- Thiết kế kiến trúc tách riêng thư mục bootstrap (tạo S3 và DynamoDB giữ cố định) với thư mục infra (gọi các module vpc, ec2, alb cho 2 workspace dev và prod) và vẽ sơ đồ kiến trúc:
  - Workspace dev: VPC 10.0.0.0/16, 2 public subnet 10.0.1.0/24 (us-east-1a) và 10.0.2.0/24 (us-east-1b), EC2 t3.micro.
  - Workspace prod: VPC 10.1.0.0/16, 2 public subnet 10.1.1.0/24 (us-east-1a) và 10.1.2.0/24 (us-east-1b), EC2 t3.small.
  - Bảo mật mạng: ALB Security Group mở cổng HTTP 80 ra ngoài; EC2 Security Group chỉ nhận HTTP 80 từ ALB.
- Triển khai thực tế lớp nền tảng trên AWS Learner Lab:
  - Tạo S3 bucket tf-state-tai, bật Versioning (Enabled), mã hóa SSE-S3 (AES-256), bật Block all public access (On) và gắn đủ 4 tag (Project=terraform-state-locking, Owner=24110321-24110267, Environment=bootstrap, ManagedBy=Terraform).
  - Tạo bảng DynamoDB tf-locks với Partition key LockID (String), chế độ On-demand (PAY_PER_REQUEST), trạng thái Active và gắn tự động đủ 4 tag qua default_tags.
  - Kiểm tra LabRole trên IAM Console và chạy kiểm chứng bucket tf-state-tai cùng bảng tf-locks trên AWS CloudShell.
- Xử lý lỗi gặp phải: khi chạy terraform apply tạo trực tiếp resource aws_s3_bucket thì AWS Learner Lab báo lỗi 403 do chính sách SCP chặn quyền s3:GetBucketObjectLockConfiguration. Nhóm chuyển sang tạo và gắn tag bucket gốc bằng script AWS CLI (bootstrap/create_bucket.sh), rồi dùng data source aws_s3_bucket trong Terraform để tiếp tục quản lý versioning, mã hóa, chặn public và bảng DynamoDB. Sau khi chỉnh sửa, chạy terraform plan đã báo No changes.

## 2. Công việc và số giờ của từng thành viên

| Thành viên | MSSV | Vai trò | Công việc thực hiện trong tuần 1 | Số giờ |
| :--- | :--- | :--- | :--- | :---: |
| Phạm Tấn Tài | 24110321 | Trưởng nhóm | Tìm hiểu remote state S3/DynamoDB và giới hạn Learner Lab (2h); cài Terraform, AWS CLI, cấu hình kết nối AWS và khởi tạo repo Git, .gitignore (1.5h); viết code bootstrap, xử lý lỗi SCP và triển khai thật S3 tf-state-tai, DynamoDB tf-locks kèm tag (3.5h); chụp bằng chứng CLI/Console, tổ chức evidence/week-1 và tổng hợp báo cáo tuần 1 (2h) | 9 giờ |
| Trương Anh Kiệt | 24110267 | Thành viên | Tìm hiểu VPC (2 AZ), ALB, EC2, LabRole, CloudShell và chuẩn bị khung so sánh Terraform với CloudFormation (2.5h); thiết kế dải mạng dev/prod, quy ước tag và hoàn thiện sơ đồ kiến trúc bằng draw.io (3h); cài công cụ, clone repo và rà soát code bootstrap, .gitignore (1.5h); kiểm tra chéo tài nguyên trên AWS Console, IAM LabRole và AWS CloudShell (2h) | 9 giờ |

## 3. Danh sách commit trong tuần 1 trên GitHub

Repo chính: https://github.com/Kazesalsa/terraform_aws

- [7f2c3a3](https://github.com/Kazesalsa/terraform_aws/commit/7f2c3a3) (08/12/2026) - init repo with gitignore
- [b7953c8](https://github.com/Kazesalsa/terraform_aws/commit/b7953c8) (09/12/2026) - add readme and module folders
- [6c36d87](https://github.com/Kazesalsa/terraform_aws/commit/6c36d87) (10/12/2026) - add architecture diagram
- [f9b13d9](https://github.com/Kazesalsa/terraform_aws/commit/f9b13d9) (10/12/2026) - add terraform bootstrap for s3 and dynamodb
- [5f86d76](https://github.com/Kazesalsa/terraform_aws/commit/5f86d76) (10/12/2026) - add bucket script and update readme
- [056cacf](https://github.com/Kazesalsa/terraform_aws/commit/056cacf) (10/12/2026) - add week 1 screenshots and report
- [ba8fb92](https://github.com/Kazesalsa/terraform_aws/commit/ba8fb92) (11/12/2026) - add week 1 evidence folder with screenshots and verify log

## 4. Bằng chứng triển khai tuần 1 (evidence/week-1/)

Toàn bộ ảnh chụp và log đều hiển thị rõ Account ID (291512152185), Region (us-east-1) và thời gian thực hiện:

- Thư mục tổng hợp: https://github.com/Kazesalsa/terraform_aws/tree/main/evidence/week-1
- Sơ đồ kiến trúc: [architecture-diagram.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-1/architecture-diagram.png) (file nguồn draw.io: [architecture-diagram.drawio](https://github.com/Kazesalsa/terraform_aws/blob/main/docs/architecture-diagram.drawio))
- Ảnh CLI kiểm tra tài khoản, outputs và terraform plan: [01_cli_bootstrap.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-1/01_cli_bootstrap.png)
- Ảnh S3 bucket tf-state-tai bật Versioning Enabled: [02_s3_versioning.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-1/02_s3_versioning.png)
- Ảnh S3 bucket tf-state-tai bật Block all public access: [03_s3_block_public_access.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-1/03_s3_block_public_access.png)
- Ảnh bảng DynamoDB tf-locks (LockID, On-demand, Active): [04_dynamodb_overview.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-1/04_dynamodb_overview.png)
- Ảnh bảng DynamoDB tf-locks (Encryption và 4 tags Project, Owner, ManagedBy, Environment): [05_dynamodb_tags.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-1/05_dynamodb_tags.png)
- Ảnh IAM Roles xác nhận dùng LabRole có sẵn: [06_iam_labrole.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-1/06_iam_labrole.png)
- Ảnh AWS CloudShell (us-east-1) kiểm chứng tf-state-tai và tf-locks: [07_cloudshell_verify.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-1/07_cloudshell_verify.png)
- File log kết quả kiểm chứng CLI: [bootstrap_verify.log](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-1/bootstrap_verify.log)

## 5. Kế hoạch tuần 2 (12/12 - 18/12/2026)

- Hoàn thiện 3 module Terraform: modules/vpc (2 AZ, public subnets, IGW, route table, security groups), modules/ec2 (chạy user_data hiển thị workspace, instance ID, AZ và gắn LabInstanceProfile) và modules/alb (ALB, target group, listener HTTP 80).
- Cấu hình infra/backend.tf kết nối remote state về S3 tf-state-tai và khóa bằng DynamoDB tf-locks.
- Triển khai và kiểm thử 2 workspace dev và prod, mở DNS của ALB trên trình duyệt kiểm tra cân bằng tải qua lại giữa 2 AZ.
- Kiểm thử làm việc nhóm 2 người: đồng bộ chung một remote state trên S3 và chạy terraform apply song song để chứng minh DynamoDB lock chặn ghi đè đồng thời.
