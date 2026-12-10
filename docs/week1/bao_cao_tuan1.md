# Báo Cáo Tuần 1 — Đề tài: Terraform on AWS Learner Lab: State Management on S3 with DynamoDB Locking

- **Môn học:** Cloud Computing (Đợt 2 - HK1 2026–2027) — Lớp `CLCO332779_01UTExMC`
- **Giảng viên hướng dẫn:** ThS. Huỳnh Xuân Phụng
- **Thời gian thực hiện Tuần 1:** 04/12/2026 – 11/12/2026
- **Thành viên nhóm:**
  - **Phạm Tấn Tài** (`24110321`) — Trưởng nhóm
  - **Trương Anh Kiệt** (`24110267`) — Thành viên
- **Repository GitHub:** https://github.com/Kazesalsa/terraform_aws

---

## 1. Công việc đã hoàn thành trong Tuần 1

### 1.1. Nghiên cứu dịch vụ AWS & giới hạn Learner Lab
- Tìm hiểu vai trò của 6 dịch vụ trọng tâm: **Amazon S3** (lưu Remote State kèm Versioning, SSE-S3 AES-256, Block Public Access), **Amazon DynamoDB** (bảng khóa trạng thái theo Partition Key `LockID` chế độ `PAY_PER_REQUEST`), **Amazon VPC** (mạng ảo 2 AZ cho ALB), **Amazon EC2** (máy chủ web mẫu), **Elastic Load Balancing (ALB)**, và **AWS CloudShell**.
- Xác nhận quy định AWS Academy Learner Lab: sử dụng duy nhất region **`us-east-1`**, sử dụng sẵn **`LabRole` / `LabInstanceProfile`** (không tạo IAM User/Role mới), quản lý credentials tạm thời theo phiên 4 tiếng từ *AWS Details* (không commit lên Git), gắn thẻ bắt buộc `Project` và `Owner`.

### 1.2. Thiết kế kiến trúc & Vẽ sơ đồ (Architecture Diagram)
- Chốt thiết kế hệ thống chia 2 lớp: lớp nền tảng Remote Backend (`bootstrap/`: S3 + DynamoDB) và lớp hạ tầng triển khai theo Terraform Modules (`vpc`, `ec2`, `alb`, `monitoring`) hỗ trợ 2 môi trường độc lập bằng Terraform Workspaces:
  - **`dev`:** VPC `10.0.0.0/16`, 2 Public Subnets (`10.0.1.0/24` tại `us-east-1a`, `10.0.2.0/24` tại `us-east-1b`), EC2 `t3.micro`.
  - **`prod`:** VPC `10.1.0.0/16`, 2 Public Subnets (`10.1.1.0/24` tại `us-east-1a`, `10.1.2.0/24` tại `us-east-1b`), EC2 `t3.small`.
  - **Bảo mật mạng:** Chỉ ALB Security Group mở HTTP `:80` ra Internet; EC2 Security Group chỉ cho phép HTTP `:80` đi từ ALB Security Group.
- Hoàn thiện sơ đồ kiến trúc (`docs/architecture-diagram.png` và file nguồn `docs/architecture-diagram.drawio`).

### 1.3. Triển khai hạ tầng nền tảng trên AWS Learner Lab & áp dụng Tags
- Khởi tạo khung thư mục dự án trên Git (`bootstrap/`, `modules/{vpc,ec2,alb}/`, `infra/`, `docs/`, `.gitignore` chặn `.terraform/`, `*.tfstate*`, `*.tfvars`, credentials).
- Triển khai thành công lớp nền tảng trên tài khoản AWS Learner Lab (`Account ID: 291512152185`, `Region: us-east-1`):
  - **Amazon S3 Bucket:** `tf-state-tai` (`arn:aws:s3:::tf-state-tai`) — đã bật **Versioning (`Enabled`)**, mã hóa **SSE-S3 (`AES256`)**, bật **Block all public access (`4/4 On`)**, và gắn đủ 4 tags (`Project=terraform-state-locking`, `Owner=24110321-24110267`, `Environment=bootstrap`, `ManagedBy=Terraform`).
  - **Amazon DynamoDB Table:** `tf-locks` (`arn:aws:dynamodb:us-east-1:291512152185:table/tf-locks`) — Partition Key **`LockID (String)`**, chế độ **`PAY_PER_REQUEST` (On-demand)**, trạng thái **`ACTIVE`**, gắn tự động đủ 4 tags qua `default_tags`.
  - **IAM & CloudShell:** Đã kiểm chứng `LabRole` có sẵn trên IAM Console và xác nhận tài nguyên bằng **AWS CloudShell** tại `us-east-1`.
- **Xử lý sự cố thực tế gặp phải (Troubleshooting):** Trong quá trình chạy `terraform apply`, AWS Academy Organization SCP chặn quyền `s3:GetBucketObjectLockConfiguration` (lỗi 403 khi resource `aws_s3_bucket` đọc lại cấu hình). Nhóm đã xử lý bằng cách tạo & gắn tag bucket gốc qua AWS CLI (`bootstrap/create_bucket.sh`), dùng `data "aws_s3_bucket"` để tham chiếu, và tiếp tục quản lý toàn bộ Versioning, Encryption, Block Public Access và bảng DynamoDB bằng Terraform (`terraform plan` đạt `No changes`).

---

## 2. Bảng phân công & Nhật ký giờ làm (Worklog Tuần 1)

| Sinh viên | MSSV | Vai trò | Công việc thực hiện trong Tuần 1 | Số giờ |
| :--- | :--- | :--- | :--- | :---: |
| **Phạm Tấn Tài** | `24110321` | Trưởng nhóm | • Nghiên cứu Terraform Remote State (S3 + DynamoDB Locking) & giới hạn Learner Lab (2h)<br>• Cài đặt AWS CLI v2, Terraform, cấu hình kết nối Learner Lab và dựng khung repo Git + `.gitignore` (1.5h)<br>• Viết code `bootstrap/` (`versions.tf`, `providers.tf`, `variables.tf`, `main.tf`, `outputs.tf`, `create_bucket.sh`), xử lý lỗi SCP và triển khai thực tế lên `us-east-1` (3.5h)<br>• Chụp minh chứng CLI/Console, tổng hợp PDF & nộp Báo cáo Tuần 1 (2h) | **9 giờ** |
| **Trương Anh Kiệt** | `24110267` | Thành viên | • Nghiên cứu dịch vụ VPC (2 AZ), ALB, EC2, IAM `LabRole`, CloudShell và lập khung so sánh Terraform vs. CloudFormation (2.5h)<br>• Thiết kế quy hoạch mạng (`dev`/`prod`), quy ước đặt tên, tagging và hoàn thiện sơ đồ kiến trúc (`draw.io`) (3h)<br>• Cài đặt công cụ, clone repo Git và rà soát cấu hình `bootstrap/` cùng quy tắc bảo mật credentials (1.5h)<br>• Đối chiếu cấu hình S3/DynamoDB/IAM `LabRole` & kiểm chứng tài nguyên trên AWS CloudShell (2h) | **9 giờ** |

---

## 3. Minh chứng đính kèm
Toàn bộ sơ đồ kiến trúc và **7 ảnh chụp minh chứng** (đều hiển thị rõ **Account ID `291512152185`**, **Region `us-east-1`**, và **Thời gian `10/12/2026`**) được đính kèm trong file PDF `BaoCao_Tuan1_24110321_24110267.pdf` và lưu tại thư mục `docs/week1/` trên GitHub.

---

## 4. Khai báo sử dụng LLM / AI hỗ trợ
- **Có sử dụng LLM/AI hỗ trợ:** **Có**
- **Phạm vi AI hỗ trợ:** Gợi ý cấu trúc thư mục chuẩn Terraform, hỗ trợ tạo khung code `bootstrap/`, hỗ trợ chẩn đoán lỗi SCP `s3:GetBucketObjectLockConfiguration` của AWS Learner Lab, hỗ trợ hoàn thiện bản vẽ sơ đồ kiến trúc và rà soát bố cục báo cáo Tuần 1.
- **Phần nhóm tự thực hiện & kiểm chứng:** Nhóm tự thiết lập môi trường trên máy cá nhân, kết nối tài khoản AWS Academy Learner Lab bằng credentials phiên làm việc, trực tiếp chạy triển khai S3 (`tf-state-tai`) và DynamoDB (`tf-locks`), kiểm chứng trên AWS Console & CloudShell, chụp toàn bộ minh chứng và rà soát nắm vững từng cấu hình để sẵn sàng giải thích khi vấn đáp.

---

## 5. Kế hoạch Tuần 2 (12/12 – 18/12/2026)
1. Viết hoàn chỉnh 3 Terraform modules cốt lõi: `modules/vpc` (2 AZ, Public Subnets, IGW, Route Table, Security Groups), `modules/ec2` (Web Servers có `user_data` hiển thị Workspace/Instance ID/AZ, gắn `LabInstanceProfile`), và `modules/alb` (ALB + Target Group + Listener HTTP `:80`).
2. Cấu hình `infra/backend.tf` kết nối Remote State lên S3 (`tf-state-tai`) và State Locking qua DynamoDB (`tf-locks`).
3. Thiết lập và chạy kiểm thử 2 workspaces **`dev`** và **`prod`**, mở trình duyệt truy cập DNS của ALB kiểm tra cân bằng tải giữa 2 AZ.
4. Thực hiện kịch bản làm việc nhóm 2 người: kiểm chứng đồng bộ state giữa 2 máy và demo **DynamoDB Lock** chặn chạy `terraform apply` đồng thời.
