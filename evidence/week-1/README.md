# Evidence — Week 1 (04/12/2026 - 11/12/2026)

- Account ID: 291512152185
- Region: us-east-1 (N. Virginia)
- Tags: Project=terraform-state-locking, Owner=24110321-24110267

## Danh sách bằng chứng

1. [architecture-diagram.png](architecture-diagram.png) — Sơ đồ kiến trúc tổng thể hệ thống (file nguồn draw.io tại `docs/architecture-diagram.drawio`)
2. [01_cli_bootstrap.png](01_cli_bootstrap.png) — Terminal CLI kiểm tra danh tính AWS, thời gian, `terraform output` và `terraform plan` (`No changes`)
3. [02_s3_versioning.png](02_s3_versioning.png) — S3 bucket `tf-state-tai` đã bật Bucket Versioning: Enabled
4. [03_s3_block_public_access.png](03_s3_block_public_access.png) — S3 bucket `tf-state-tai` đã bật Block all public access: On
5. [04_dynamodb_overview.png](04_dynamodb_overview.png) — Bảng DynamoDB `tf-locks` với Partition key `LockID (String)`, On-demand, Active
6. [05_dynamodb_tags.png](05_dynamodb_tags.png) — Bảng DynamoDB `tf-locks` với Encryption và đủ 4 tags (`Project`, `Owner`, `ManagedBy`, `Environment`)
7. [06_iam_labrole.png](06_iam_labrole.png) — IAM Roles xác nhận dùng `LabRole` có sẵn
8. [07_cloudshell_verify.png](07_cloudshell_verify.png) — AWS CloudShell (`us-east-1`) xác nhận `tf-state-tai` và `tf-locks`
9. [bootstrap_verify.log](bootstrap_verify.log) — Log kết quả kiểm chứng CLI

---

### Sơ đồ kiến trúc
![Architecture Diagram](architecture-diagram.png)

### Ảnh chụp minh chứng thực tế
![CLI Bootstrap](01_cli_bootstrap.png)
![S3 Versioning](02_s3_versioning.png)
![S3 Block Public Access](03_s3_block_public_access.png)
![DynamoDB Overview](04_dynamodb_overview.png)
![DynamoDB Tags](05_dynamodb_tags.png)
![IAM LabRole](06_iam_labrole.png)
![CloudShell Verify](07_cloudshell_verify.png)
