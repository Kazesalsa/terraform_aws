# Terraform on AWS Learner Lab: State Management on S3 with DynamoDB Locking

- **Môn học:** Cloud Computing (Đợt 2 - HK1 2026–2027) — HCMUTE (`CLCO332779_01UTExMC`)
- **Giảng viên hướng dẫn:** ThS. Huỳnh Xuân Phụng
- **Nhóm thực hiện:**
  - Phạm Tấn Tài (`24110321`) — Trưởng nhóm
  - Trương Anh Kiệt (`24110267`) — Thành viên

## Cấu trúc dự án
- `bootstrap/`: Khởi tạo S3 Bucket (Remote State) + DynamoDB Table (`LockID`)
- `modules/`: Các module Terraform (`vpc`, `ec2`, `alb`)
- `infra/`: Cấu hình chính gọi modules và phân tách workspace `dev` / `prod`
- `docs/`: Sơ đồ kiến trúc và minh chứng theo tuần
