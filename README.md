# Terraform on AWS Learner Lab: State Management on S3 with DynamoDB Locking

- **Môn học:** Cloud Computing (Đợt 2 - HK1 2026–2027) — HCMUTE (`CLCO332779_01UTExMC`)
- **Giảng viên hướng dẫn:** ThS. Huỳnh Xuân Phụng
- **Nhóm thực hiện (2 thành viên):**
  - **Phạm Tấn Tài** — MSSV: `24110321` *(Trưởng nhóm)*
  - **Trương Anh Kiệt** — MSSV: `24110267`

---

## 1. Mục tiêu đề tài
- Triển khai hạ tầng AWS theo mô hình **Infrastructure as Code (IaC)** với **Terraform** chia module tái sử dụng (`vpc`, `ec2`, `alb`, `monitoring`).
- Thiết lập **Remote State trên Amazon S3** (bật Versioning, mã hóa AES-256, chặn truy cập công khai) kết hợp **State Locking bằng Amazon DynamoDB (`LockID`)**.
- Làm việc nhóm 2 người đồng bộ trên cùng một Remote State, hỗ trợ đa môi trường với **Terraform Workspaces (`dev` / `prod`)**, kiểm thử khóa đồng thời và so sánh **Terraform vs. AWS CloudFormation**.

---

## 2. Sơ đồ kiến trúc
![AWS Architecture Diagram](docs/architecture-diagram.png)

*(File nguồn chỉnh sửa bằng draw.io: `docs/architecture-diagram.drawio`)*

---

## 3. Cấu trúc thư mục dự án
```text
terraform-aws-state-locking/
├── bootstrap/                 # Tuần 1: Tạo S3 Bucket (State) + DynamoDB Table (LockID)
│   ├── versions.tf
│   ├── providers.tf
│   ├── variables.tf
│   ├── main.tf
│   └── outputs.tf
├── modules/                   # Tuần 2-3: Các Terraform modules tái sử dụng
│   ├── vpc/                   # VPC, 2 Public Subnets (2 AZ), IGW, Route Table, Security Groups
│   ├── ec2/                   # EC2 Web Servers (t3.micro/t3.small, user_data demo)
│   └── alb/                   # Application Load Balancer, Target Group, Listener HTTP :80
├── infra/                     # Tuần 2-3: Cấu hình chính gọi modules + backend S3/DynamoDB + dev/prod workspaces
├── docs/                      # Sơ đồ kiến trúc (png, drawio) và tài liệu báo cáo
│   ├── architecture-diagram.png
│   └── architecture-diagram.drawio
├── evidence/                  # Bằng chứng triển khai theo từng tuần (ảnh chụp, log CLI)
│   └── week-1/
├── .gitignore                 # Chặn .terraform/, *.tfstate*, *.tfvars, credentials
└── README.md
```

---

## 4. Quy ước & Tuân thủ AWS Academy Learner Lab
- **Region:** Chỉ sử dụng `us-east-1` (N. Virginia).
- **IAM:** Chỉ sử dụng `LabRole` / `LabInstanceProfile` có sẵn (không tạo IAM User/Role mới).
- **Tags bắt buộc (áp dụng tự động qua `default_tags`):**
  - `Project = "terraform-state-locking"`
  - `Owner = "24110321-24110267"`
  - `Environment = "bootstrap" | "dev" | "prod"`
  - `ManagedBy = "Terraform"`
- **Bảo mật Credentials:** Mỗi phiên Learner Lab (4 tiếng), lấy credentials tạm từ **AWS Details → AWS CLI** và dán trực tiếp vào `~/.aws/credentials` trên máy cá nhân. **Tuyệt đối không commit credentials hoặc file `.tfstate` lên Git.**

---

## 5. Hướng dẫn chạy Tuần 1 (`bootstrap/`)

### Bước 1: Kiểm tra kết nối AWS Learner Lab
```bash
terraform -v && aws --version
aws sts get-caller-identity && aws configure get region && date
```

### Bước 2: Khởi tạo S3 Bucket & DynamoDB Table
```bash
cd bootstrap
./create_bucket.sh      # Tạo & gắn tag cho S3 bucket qua AWS CLI (tránh lỗi SCP GetBucketObjectLockConfiguration)
terraform init
terraform validate
terraform plan
terraform apply
```

> **Ghi chú kỹ thuật thực tế trên AWS Learner Lab:** AWS Academy áp dụng Organization SCP chặn quyền `s3:GetBucketObjectLockConfiguration`, trong khi resource `aws_s3_bucket` của Terraform tự động gọi API này lúc đọc trạng thái. Do đó nhóm tạo & gắn tag bucket gốc bằng AWS CLI (`bootstrap/create_bucket.sh`), sau đó dùng `data "aws_s3_bucket"` trong Terraform để quản lý **Versioning**, **Encryption (AES-256)**, **Block Public Access** và bảng **DynamoDB (`LockID`)**.

### Bước 3: Kiểm tra lại trên AWS CLI / AWS CloudShell
```bash
aws s3 ls
aws s3api get-bucket-versioning --bucket tf-state-tai
aws s3api get-bucket-encryption --bucket tf-state-tai
aws s3api get-public-access-block --bucket tf-state-tai
aws s3api get-bucket-tagging --bucket tf-state-tai
aws dynamodb describe-table --table-name tf-locks --query "Table.{Name:TableName,Status:TableStatus,KeySchema:KeySchema,Billing:BillingModeSummary.BillingMode}"
```

> **Lưu ý:** Giữ nguyên S3 Bucket và DynamoDB Table sau khi chạy `bootstrap/` để dùng làm Remote Backend cho Tuần 2–4. Các tài nguyên hạ tầng trong `infra/` (VPC/ALB/EC2) sẽ luôn được dọn bằng `terraform destroy` sau mỗi buổi thực hành.
