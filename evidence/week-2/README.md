# Evidence — Week 2 (12/12/2026 - 18/12/2026)

- Region: us-east-1 (N. Virginia)
- S3 Remote Backend: tf-state-tai (env:/dev/terraform.tfstate, env:/prod/terraform.tfstate)
- DynamoDB Lock Table: tf-locks (Partition Key: LockID)
- Tags: Project=terraform-state-locking, Owner=24110321-24110267

## Danh sách bằng chứng Tuần 2

### 1. Log thực thi CLI
- [week2_deploy_verify.log](week2_deploy_verify.log) — Log `terraform init`, tạo workspace `dev` & `prod`, `terraform plan` / `apply`, kiểm tra cân bằng tải HTTP qua ALB giữa 2 AZ (`us-east-1a`, `us-east-1b`), và kiểm tra file state trên S3.
- [dynamodb_lock_test.log](dynamodb_lock_test.log) — Log kiểm thử 2 phiên chạy đồng thời trên cùng state: bản ghi `LockID` đang giữ khóa trong DynamoDB và thông báo chặn `Error acquiring the state lock`.
- [week2_destroy.log](week2_destroy.log) — Log `terraform destroy` dọn sạch tài nguyên `prod` và `dev` cuối phiên thực hành để tiết kiệm chi phí AWS Learner Lab.

### 2. Ảnh chụp màn hình (hiển thị rõ Account ID, Region us-east-1 và Thời gian)
1. `01_s3_workspaces_state.png` — S3 bucket `tf-state-tai` chứa thư mục `env:/` phân tách riêng 2 file state của `dev` và `prod`.
2. `02_ec2_alb_console.png` — AWS Console hiển thị các EC2 instances (`tf-lab-dev-web-1`, `tf-lab-dev-web-2`) và Application Load Balancer (`tf-lab-dev-alb`) trạng thái Active/Healthy trên 2 AZ.
3. `03_alb_browser_az1a.png` — Trình duyệt truy cập DNS của ALB hiển thị trang web từ máy chủ tại `us-east-1a`.
4. `04_alb_browser_az1b.png` — Trình duyệt tải lại (F5) cùng DNS của ALB chuyển sang máy chủ tại `us-east-1b` (chứng minh cân bằng tải hoạt động).
5. `05_dynamodb_active_lock.png` — Bảng DynamoDB `tf-locks` xuất hiện bản ghi khóa `LockID` (`OperationTypeApply`) khi thành viên 1 đang giữ phiên `terraform apply`.
6. `06_cli_lock_blocked.png` — Terminal thành viên 2 / AWS CloudShell chạy đồng thời bị chặn với thông báo `Error acquiring the state lock`.
7. `07_cli_destroy_cleanup.png` — Terminal chạy `terraform destroy` dọn dẹp tài nguyên sau buổi thực hành.
