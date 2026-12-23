# Terraform on AWS Learner Lab: State Management on S3 with DynamoDB Locking

- **Môn học:** Cloud Computing (Đợt 2 - HK1 2026–2027) — HCMUTE (`CLCO332779_01UTExMC`)
- **Giảng viên hướng dẫn:** ThS. Huỳnh Xuân Phụng
- **Nhóm thực hiện (2 thành viên):**
  - **Phạm Tấn Tài** — MSSV: `24110321` *(Trưởng nhóm)*
  - **Trương Anh Kiệt** — MSSV: `24110267`

---

## 1. Mục tiêu đề tài
- Triển khai hạ tầng AWS theo mô hình **Infrastructure as Code (IaC)** với **Terraform** chia module tái sử dụng (`vpc`, `ec2`, `alb`).
- Thiết lập **Remote State trên Amazon S3 (`tf-state-tai`)** (Versioning, mã hóa AES-256, chặn truy cập công khai) kết hợp **State Locking bằng Amazon DynamoDB (`tf-locks`, khóa `LockID`)**.
- Làm việc nhóm 2 người đồng bộ trên cùng một Remote State, phân tách môi trường với **Terraform Workspaces (`dev` / `prod`)**, kiểm thử khóa đồng thời và so sánh **Terraform vs. AWS CloudFormation**.

---

## 2. Sơ đồ kiến trúc
![AWS Architecture Diagram](docs/architecture-diagram.png)

*(File nguồn chỉnh sửa bằng draw.io: `docs/architecture-diagram.drawio`)*

---

## 3. Cấu trúc thư mục dự án
```text
terraform-aws-state-locking/
├── .github/workflows/         # Tuần 3: GitHub Actions tự động chạy terraform fmt & validate
│   └── terraform-checks.yml
├── bootstrap/                 # Tuần 1: Tạo S3 Bucket (tf-state-tai) + DynamoDB Table (tf-locks)
│   ├── create_bucket.sh
│   ├── versions.tf
│   ├── providers.tf
│   ├── variables.tf
│   ├── main.tf
│   └── outputs.tf
├── modules/                   # Tuần 2: Các Terraform modules cốt lõi
│   ├── vpc/                   # VPC, 2 Public Subnets (2 AZ), IGW, Route Table, Security Groups
│   ├── ec2/                   # EC2 Web Servers (AL2023, LabInstanceProfile, gp3, user_data.tftpl)
│   └── alb/                   # Application Load Balancer, Target Group (/health), Listener :80
├── infra/                     # Tuần 2–3: Root stack nối S3/DynamoDB backend, workspaces & CloudWatch
│   ├── versions.tf
│   ├── backend.tf
│   ├── providers.tf
│   ├── variables.tf
│   ├── main.tf
│   ├── monitoring.tf          # CloudWatch Dashboard + Metric Alarms (EC2 CPU, ALB UnHealthy, 5XX)
│   └── outputs.tf
├── scripts/                   # Script tự động triển khai, kiểm thử khóa DynamoDB & dọn tài nguyên
│   ├── run_week2_demo.sh
│   └── test_lock_conflict.sh
├── docs/                      # Sơ đồ kiến trúc, so sánh IaC & bản nháp báo cáo tuần
│   ├── architecture-diagram.drawio
│   ├── architecture-diagram.png
│   └── terraform-vs-cloudformation.md
├── evidence/                  # Bằng chứng triển khai theo từng tuần (ảnh chụp, log CLI)
│   ├── week-1/
│   ├── week-2/
│   └── week-3/
├── .gitignore                 # Chặn .terraform/, *.tfstate*, *.tfvars, credentials
└── README.md
```

---

## 4. Quy ước & Tuân thủ AWS Academy Learner Lab
- **Region:** `us-east-1` (N. Virginia).
- **IAM:** Sử dụng `LabRole` / `LabInstanceProfile` có sẵn (không tạo IAM User/Role mới).
- **Tags bắt buộc (`default_tags`):** `Project = "terraform-state-locking"`, `Owner = "24110321-24110267"`, `Environment = "bootstrap" | "dev" | "prod"`, `ManagedBy = "Terraform"`.
- **Bảo mật Credentials:** Cập nhật credentials tạm mỗi phiên 4 giờ tại `~/.aws/credentials`. Tuyệt đối không commit credentials hoặc file `.tfstate` lên Git.

---

## 5. Hướng dẫn chạy nhanh

### Tuần 1 — Khởi tạo Backend (`bootstrap/`)
```bash
cd bootstrap
./create_bucket.sh
terraform init
terraform apply
```

### Tuần 2 — Triển khai Modules & Workspaces (`infra/`)
```bash
# Cách 1: Chạy tự động triển khai & kiểm thử cả 2 workspace dev + prod (ghi log vào evidence/week-2/)
./scripts/run_week2_demo.sh deploy

# Cách 2: Chạy từng bước thủ công
cd infra
terraform init
terraform workspace select -or-create=true dev
terraform plan
terraform apply

terraform workspace select -or-create=true prod
terraform plan
terraform apply
```

### Kiểm thử khóa đồng thời DynamoDB (`tf-locks`)
1. **Terminal 1:** `cd infra && terraform workspace select dev && terraform apply -var="project_name=terraform-state-locking-test"` *(dừng ở dòng hỏi `Enter a value:` để giữ lock)*.
2. **Terminal 2:** chạy `./scripts/test_lock_conflict.sh` *(sẽ quét bảng `tf-locks` thấy `LockID` đang giữ khóa và ghi nhận lỗi `Error acquiring the state lock` vào `evidence/week-2/dynamodb_lock_test.log`)*.
3. Quay lại **Terminal 1** gõ `no` để nhả khóa.

### Dọn dẹp tài nguyên cuối phiên Lab
```bash
./scripts/run_week2_demo.sh cleanup
```
