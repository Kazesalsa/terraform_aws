# Báo cáo tuần 3

- Đề tài: Terraform on AWS Learner Lab: State Management on S3 with DynamoDB Locking
- Lớp: CLCO332779_01UTExMC
- GVHD: ThS. Huỳnh Xuân Phụng
- Thời gian: 19/12/2026 - 25/12/2026
- Thành viên: Phạm Tấn Tài (24110321 - Trưởng nhóm), Trương Anh Kiệt (24110267)
- Repository GitHub: https://github.com/Kazesalsa/terraform_aws
- Thư mục bằng chứng tuần 3: https://github.com/Kazesalsa/terraform_aws/tree/main/evidence/week-3
- GitHub Actions CI: https://github.com/Kazesalsa/terraform_aws/actions/workflows/terraform-checks.yml

## 1. Nội dung công việc đã thực hiện trong tuần 3

Trong tuần 3, nhóm đã triển khai lớp giám sát Amazon CloudWatch cho hạ tầng EC2 và ALB, rà soát cấu hình bảo mật, thử nghiệm khôi phục phiên bản state trên S3, kiểm tra phát hiện sai lệch hạ tầng (drift detection) và cấu hình kiểm tra mã nguồn Terraform tự động bằng GitHub Actions:

- Giám sát với Amazon CloudWatch (infra/monitoring.tf và modules/alb/outputs.tf): tạo CloudWatch Dashboard tf-lab-dev-monitoring gồm 3 biểu đồ theo dõi EC2 CPUUtilization, ALB RequestCount và ALB HealthyHostCount; bổ sung 4 CloudWatch Metric Alarms theo dõi CPU EC2 vượt 80%, ALB UnHealthyHostCount và lỗi HTTP 5XX của ALB.
- Triển khai thực tế trên tài khoản nhóm (Account ID 291512152185, region us-east-1) nối trực tiếp vào backend gốc tf-state-tai và tf-locks: triển khai đủ 26 tài nguyên trên workspace dev, gửi request kiểm tra đường dẫn /health (30/30 lượt trả HTTP 200), xác nhận cả 4 CloudWatch Alarms chuyển sang trạng thái OK và biểu đồ Dashboard hiển thị dữ liệu thực tế trên AWS Console.
- Rà soát bảo mật trên tài khoản nhóm (291512152185) kết hợp kiểm tra chéo từ tài khoản thành viên (679611344929): xác nhận EC2 Security Group chỉ nhận cổng 80 từ ALB Security Group, 2 máy EC2 bắt buộc IMDSv2 (HttpTokens=required), gắn sẵn LabInstanceProfile, ổ EBS gp3 được mã hóa (Encrypted=True); S3 bucket gốc tf-state-tai bật Versioning Enabled, mã hóa SSE-S3 AES256, bật đủ 4 cờ Block Public Access và chặn tài khoản ngoài truy cập (trả mã 403 Forbidden).
- Kiểm thử khôi phục phiên bản state trên S3 bucket gốc tf-state-tai: kiểm tra 12 phiên bản lịch sử của env:/dev/terraform.tfstate lưu từ tuần 2 đến tuần 3, tải một phiên bản cũ (VersionId wgp2ZfDG9Yd5CVUGDeGQxUNebWXKZuzZ), ghi sang key thử nghiệm riêng env:/dev/restore-check.tfstate để không ảnh hưởng state đang chạy, kiểm tra trùng khớp từng byte (cùng mã SHA-256) rồi xóa key thử nghiệm.
- Kiểm thử phát hiện và khắc phục sai lệch hạ tầng (Drift Detection): sửa tay tag Name của máy chủ EC2 tf-lab-dev-web-1 ngoài Terraform (sang tf-lab-dev-web-1-week3-drift), chạy terraform plan thấy Terraform phát hiện chính xác sai lệch trên tag Name, sau đó chạy terraform apply khôi phục lại đúng tên ban đầu và chạy lại terraform plan báo No changes.
- Tự động hóa kiểm tra IaC bằng GitHub Actions (.github/workflows/terraform-checks.yml): tự động chạy terraform fmt -check -recursive và terraform validate cho cả thư mục bootstrap và infra mỗi khi push hoặc tạo pull request.
- Dọn dẹp tài nguyên cuối phiên: chạy terraform destroy xóa sạch 26 tài nguyên trên workspace dev (còn 0 EC2, 0 ALB, 0 Dashboard/Alarm đang chạy) để tiết kiệm credit Learner Lab, giữ nguyên S3 tf-state-tai và DynamoDB tf-locks cho tuần 4.

## 2. Kết quả kiểm thử tuần 3

| Hạng mục | Kết quả ghi nhận |
| :--- | :--- |
| CloudWatch Dashboard và Alarms | Triển khai thành công dashboard tf-lab-dev-monitoring và 4 alarms (ec2-web-1-high-cpu, ec2-web-2-high-cpu, alb-unhealthy-hosts, alb-elb-5xx); cả 4 alarms đều ở trạng thái OK trên AWS Console, biểu đồ ghi nhận RequestCount và HealthyHostCount = 2. |
| Bảo mật hạ tầng và S3 | EC2 dùng IMDSv2 required, LabInstanceProfile và EBS gp3 mã hóa; EC2 SG chỉ mở port 80 từ ALB SG; bucket tf-state-tai bật Versioning, SSE-S3 AES256, Block Public Access và chặn tài khoản ngoài (403 Forbidden). |
| Khôi phục S3 State Version | Thực hiện thành công trên cả bucket gốc tf-state-tai (VersionId wgp2ZfDG9Yd5CVUGDeGQxUNebWXKZuzZ) và môi trường thử nghiệm độc lập; bản khôi phục trùng khớp 100% mã băm SHA-256, giữ nguyên state hiện hành. |
| Drift Detection | Phát hiện chính xác thay đổi tag Name ngoài Terraform (Plan: 0 to add, 1 to change, 0 to destroy), khắc phục thành công qua terraform apply và xác nhận lại No changes. |
| GitHub Actions và Dọn tài nguyên | Workflow Terraform checks chạy đạt xanh trên GitHub Actions; cuối phiên đã destroy đủ 26 tài nguyên trên tài khoản nhóm 291512152185 và 22 tài nguyên trên tài khoản thử nghiệm 679611344929. |

## 3. Nhật ký công việc theo ngày (Worklog tuần 3)

| Ngày | Thành viên | Vai trò | Công việc thực hiện | Số giờ |
| :--- | :--- | :--- | :--- | :---: |
| 20/12/2026 | Phạm Tấn Tài (24110321) | Trưởng nhóm | Rà soát hiện trạng backend gốc tf-state-tai và tf-locks, cập nhật .gitignore chặn file tfplan và viết hướng dẫn thực hành tuần 3 (docs/week3/README.md) | 2 giờ |
| 20/12/2026 | Trương Anh Kiệt (24110267) | Thành viên | Nghiên cứu cấu hình GitHub Actions cho Terraform (fmt, validate) và danh sách metric CloudWatch cho EC2, ALB | 1.5 giờ |
| 21/12/2026 | Trương Anh Kiệt (24110267) | Thành viên | Viết workflow .github/workflows/terraform-checks.yml và bổ sung cấu hình CloudWatch Dashboard (infra/monitoring.tf, modules/alb/outputs.tf) | 3 giờ |
| 21/12/2026 | Phạm Tấn Tài (24110321) | Trưởng nhóm | Rà soát cấu hình bảo mật mã nguồn (Security Groups, IMDSv2, mã hóa EBS, S3 Block Public Access) và thiết kế ngưỡng cảnh báo CloudWatch Alarms | 2 giờ |
| 22/12/2026 | Phạm Tấn Tài (24110321) | Trưởng nhóm | Bổ sung 4 CloudWatch Metric Alarms (CPU EC2, ALB UnHealthyHostCount, ALB 5XX) và outputs giám sát vào infra/monitoring.tf, infra/outputs.tf; chạy fmt và validate | 2 giờ |
| 22/12/2026 | Trương Anh Kiệt (24110267) | Thành viên | Chạy kiểm tra định dạng cục bộ, chuẩn bị kịch bản kiểm thử chéo bảo mật, khôi phục state version và drift trên môi trường Learner Lab | 1.5 giờ |
| 23/12/2026 | Trương Anh Kiệt (24110267) | Thành viên | Thực hiện kiểm thử độc lập trên tài khoản Learner Lab 679611344929 (xác nhận 403 Forbidden với bucket nhóm, test CloudWatch, S3 recovery, drift, destroy) và lưu bằng chứng 00-07 | 3 giờ |
| 23/12/2026 | Phạm Tấn Tài (24110321) | Trưởng nhóm | Triển khai dev (26 tài nguyên) trên tài khoản nhóm 291512152185, kiểm chứng bảo mật, khôi phục version state trên tf-state-tai, test/fix drift, chụp ảnh AWS Console CloudWatch & S3, chạy destroy dọn sạch và tổng hợp báo cáo tuần 3 | 3 giờ |

Tổng số giờ làm việc tuần 3: Phạm Tấn Tài (24110321): 9 giờ | Trương Anh Kiệt (24110267): 9 giờ.

## 4. Danh sách commit tuần 3 trên GitHub

Repo chính: https://github.com/Kazesalsa/terraform_aws
GitHub Actions CI: https://github.com/Kazesalsa/terraform_aws/actions/workflows/terraform-checks.yml

- [bbe6390](https://github.com/Kazesalsa/terraform_aws/commit/bbe6390) (20/12/2026 - Phạm Tấn Tài) - add week 3 lab guide and ignore tfplan files
- [1d00f87](https://github.com/Kazesalsa/terraform_aws/commit/1d00f87) (21/12/2026 - Trương Anh Kiệt) - add github actions workflow for terraform fmt and validate
- [b876e92](https://github.com/Kazesalsa/terraform_aws/commit/b876e92) (21/12/2026 - Trương Anh Kiệt) - add cloudwatch dashboard for ec2 and alb
- [51d8fc6](https://github.com/Kazesalsa/terraform_aws/commit/51d8fc6) (22/12/2026 - Phạm Tấn Tài) - add cloudwatch alarms and monitoring outputs
- [78f92d7](https://github.com/Kazesalsa/terraform_aws/commit/78f92d7) (23/12/2026 - Trương Anh Kiệt) - add personal learner lab verification evidence for week 3
- [9a9a2da](https://github.com/Kazesalsa/terraform_aws/commit/9a9a2da) (23/12/2026 - Phạm Tấn Tài) - add group backend cloudwatch, s3 recovery and drift evidence

## 5. Tài liệu và bằng chứng triển khai (evidence/week-3/)

Toàn bộ ảnh chụp và log đều hiển thị rõ Account ID (tài khoản nhóm 291512152185 và tài khoản kiểm thử chéo 679611344929), Region (us-east-1) và thời gian thực hiện:

- Thư mục tổng hợp tuần 3: https://github.com/Kazesalsa/terraform_aws/tree/main/evidence/week-3
- Tài liệu rà soát bảo mật chi tiết: [02_security_review.md](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-3/02_security_review.md)
- Ảnh AWS Console CloudWatch Dashboard tf-lab-dev-monitoring (291512152185): [08_dashboard.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-3/08_dashboard.png)
- Ảnh AWS Console 4 CloudWatch Metric Alarms trạng thái OK (291512152185): [09_alarms.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-3/09_alarms.png)
- Ảnh AWS Console S3 tf-state-tai bật Show versions hiển thị 12 phiên bản state: [10_s3_versions.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-3/10_s3_versions.png)
- Log CLI triển khai dev, rà soát bảo mật, khôi phục version trên tf-state-tai và test drift: [group-backend-verify.log](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-3/group-backend-verify.log)
- Log CLI chạy terraform destroy dọn sạch 26 tài nguyên trên tài khoản nhóm: [group-backend-destroy.log](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-3/group-backend-destroy.log)
- Log kiểm tra quyền cách ly 403 Forbidden và kiểm tra cục bộ (679611344929): [aws-backend-access.log](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-3/aws-backend-access.log), [terraform-local-checks.log](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-3/terraform-local-checks.log)
- Ảnh và log kiểm thử độc lập trên Learner Lab của Kiệt (679611344929): [00_bootstrap_validate.jpg](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-3/00_bootstrap_validate.jpg), [01_terraform_apply.jpg](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-3/01_terraform_apply.jpg), [02_security_drift.jpg](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-3/02_security_drift.jpg), [04_s3_recovery.jpg](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-3/04_s3_recovery.jpg), [05_drift_and_http.jpg](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-3/05_drift_and_http.jpg), [06_cloudwatch_metrics.jpg](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-3/06_cloudwatch_metrics.jpg), [07_final_cleanup.jpg](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-3/07_final_cleanup.jpg), [personal-lab-final-run.log](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-3/personal-lab-final-run.log)

## 6. Khai báo công cụ AI

- Công cụ sử dụng: Google Gemini và ChatGPT/Codex (đã khai báo chi tiết 2 mục trên hệ thống).
- Mức độ sử dụng: nhóm dùng AI để tham khảo cấu trúc JSON widget cho aws_cloudwatch_dashboard, cách khai báo dimensions cho aws_cloudwatch_metric_alarm với ALB arn_suffix, mẫu workflow GitHub Actions chạy terraform fmt và terraform validate, và tra cứu câu lệnh AWS CLI kiểm tra S3 object versions.
- Phần nhóm tự viết và tự thực hiện: tự tích hợp file infra/monitoring.tf, infra/outputs.tf và workflow CI vào đúng cấu trúc module của nhóm; trực tiếp triển khai hạ tầng 26 tài nguyên trên AWS Learner Lab tài khoản nhóm (291512152185) và kiểm thử độc lập trên tài khoản thành viên (679611344929); tự thực hiện rà soát bảo mật, khôi phục phiên bản state cũ trên bucket tf-state-tai, tạo và khắc phục sai lệch drift tag EC2, chụp ảnh AWS Console CloudWatch/S3, chạy terraform destroy dọn sạch cuối phiên và tổng hợp báo cáo tuần 3.

## 7. Kế hoạch tuần 4 (26/12/2026 - 01/01/2027)

- Chạy kiểm thử tổng thể toàn bộ luồng plan, apply và destroy trên cả 2 workspace dev và prod kèm lớp giám sát CloudWatch.
- Rà soát tối ưu chi phí AWS Learner Lab, thống kê tổng chi phí thực tế cuối đợt và đảm bảo dọn sạch toàn bộ tài nguyên không cần thiết sau kiểm thử.
- Hoàn thiện báo cáo tổng kết cuối kỳ (tích hợp sơ đồ kiến trúc, kết quả thử nghiệm và bảng so sánh Terraform với CloudFormation) và quay video demo không quá 10 phút chuẩn bị phản biện.
