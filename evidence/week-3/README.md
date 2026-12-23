# Minh chứng tuần 3 (19/12/2026 - 25/12/2026)

- Region: `us-east-1` (N. Virginia)
- Tài khoản nhóm (backend gốc `tf-state-tai` + `tf-locks`): `291512152185` (Phạm Tấn Tài)
- Tài khoản kiểm thử độc lập (kiểm chứng cách ly quyền truy cập & chạy thử module): `679611344929` (Trương Anh Kiệt)

## 1. Bằng chứng trên tài khoản nhóm & backend gốc (Account 291512152185)

| Tệp | Nội dung |
| :--- | :--- |
| [08_dashboard.png](08_dashboard.png) | Ảnh AWS Console biểu đồ CloudWatch Dashboard `tf-lab-dev-monitoring` (EC2 CPU, ALB RequestCount, ALB HealthyHostCount). |
| [09_alarms.png](09_alarms.png) | Ảnh AWS Console danh sách 4 CloudWatch Metric Alarms (EC2 CPU, ALB UnHealthyHostCount, ALB HTTP 5XX) đều trạng thái `OK`. |
| [10_s3_versions.png](10_s3_versions.png) | Ảnh AWS Console S3 bucket gốc `tf-state-tai` (`env:/dev/terraform.tfstate`) bật **Show versions** hiển thị lịch sử phiên bản Tuần 2–Tuần 3. |
| [group-backend-verify.log](group-backend-verify.log) | Log CLI triển khai 26 tài nguyên trên `dev`, gửi 30 request `/health`, rà soát bảo mật, khôi phục phiên bản state cũ từ `tf-state-tai` (trùng SHA-256) và kiểm thử + khắc phục drift tag EC2. |
| [group-backend-destroy.log](group-backend-destroy.log) | Log CLI chạy `terraform destroy` xóa sạch 26 tài nguyên `dev`, xác nhận 0 EC2 / 0 ALB / 0 Alarm đang chạy và giữ nguyên `tf-state-tai`, `tf-locks`. |
| [02_security_review.md](02_security_review.md) | Báo cáo rà soát bảo mật mã nguồn và đối chiếu thực tế trên cả tài khoản nhóm `291512152185` và tài khoản kiểm thử chéo `679611344929`. |

## 2. Bằng chứng kiểm thử độc lập & kiểm tra cục bộ (Account 679611344929)

| Tệp | Nội dung |
| :--- | :--- |
| [terraform-local-checks.log](terraform-local-checks.log) | Log chạy `terraform fmt -check` và `terraform validate` cục bộ cho `bootstrap/` và `infra/`. |
| [aws-backend-access.log](aws-backend-access.log) | Log chứng minh tài khoản ngoài (`679611344929`) truy cập bucket `tf-state-tai` bị chặn `403 Forbidden`. |
| [00_bootstrap_validate.jpg](00_bootstrap_validate.jpg), [01_terraform_apply.jpg](01_terraform_apply.jpg) | Ảnh terminal Learner Lab xác nhận validate và triển khai hạ tầng thử nghiệm trên tài khoản `679611344929`. |
| [02_security_drift.jpg](02_security_drift.jpg), [03_first_cleanup.jpg](03_first_cleanup.jpg) | Ảnh kiểm tra bảo mật, phát hiện drift và dọn tài nguyên lần chạy đầu. |
| [04_s3_recovery.jpg](04_s3_recovery.jpg), [05_drift_and_http.jpg](05_drift_and_http.jpg) | Ảnh kiểm thử khôi phục state version, hoàn tác drift tag EC2 và kiểm tra HTTP. |
| [06_cloudwatch_metrics.jpg](06_cloudwatch_metrics.jpg), [07_final_cleanup.jpg](07_final_cleanup.jpg) | Ảnh truy vấn chỉ số CloudWatch qua CLI và kết quả `terraform destroy` lần chạy cuối trên lab cá nhân. |
| [personal-lab-first-run.log](personal-lab-first-run.log), [personal-lab-final-run.log](personal-lab-final-run.log) | Tổng hợp kết quả CLI của 2 lượt chạy kiểm thử trên tài khoản `679611344929`. |
