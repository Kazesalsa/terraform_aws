# Minh chứng Tuần 1 (04/12 – 11/12/2026)

Toàn bộ ảnh chụp đều hiển thị đầy đủ **Account ID (`291512152185`)**, **Region (`us-east-1`)**, và **Thời gian (`10/12/2026`)**:

1. `01_cli_bootstrap.png` — Terminal CLI kiểm tra `aws sts get-caller-identity`, `date`, `terraform output` (`tf-state-tai`, `tf-locks`, `us-east-1`) và `terraform plan` (`No changes`).
2. `02_s3_versioning.png` — AWS Console S3 bucket `tf-state-tai` (tab Properties: ARN, Region `us-east-1`, **Bucket Versioning: Enabled**).
3. `03_s3_block_public_access.png` — AWS Console S3 bucket `tf-state-tai` (tab Permissions: **Block all public access: On**).
4. `04_dynamodb_overview.png` — AWS Console bảng DynamoDB `tf-locks` (Partition key **`LockID (String)`**, **`On-demand`**, trạng thái **`Active`**).
5. `05_dynamodb_tags.png` — AWS Console bảng DynamoDB `tf-locks` (Encryption + 4 tags bắt buộc: `Project`, `Owner`, `ManagedBy`, `Environment`).
6. `06_iam_labrole.png` — AWS Console IAM Roles xác nhận sử dụng **`LabRole`** có sẵn (không tạo IAM User/Role mới).
7. `07_cloudshell_verify.png` — **AWS CloudShell (`us-east-1`)** kiểm tra danh tính và xác nhận bucket `tf-state-tai` cùng bảng `tf-locks`.
