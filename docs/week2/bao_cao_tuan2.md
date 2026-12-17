# Báo cáo tuần 2

- Đề tài: Terraform on AWS Learner Lab: State Management on S3 with DynamoDB Locking
- Lớp: CLCO332779_01UTExMC
- GVHD: ThS. Huỳnh Xuân Phụng
- Thời gian: 12/12/2026 - 18/12/2026
- Thành viên: Phạm Tấn Tài (24110321 - Trưởng nhóm), Trương Anh Kiệt (24110267)
- Repository GitHub: https://github.com/Kazesalsa/terraform_aws
- Thư mục bằng chứng tuần 2: https://github.com/Kazesalsa/terraform_aws/tree/main/evidence/week-2

## 1. Nội dung công việc đã thực hiện trong tuần 2

Trong tuần 2, nhóm đã viết các module hạ tầng chính bằng Terraform, kết nối vào S3 và DynamoDB đã tạo ở tuần 1 và chạy kiểm thử trên AWS Learner Lab (region us-east-1):

- Viết 3 module tách riêng trong thư mục modules gồm vpc (tạo mạng, subnet trên 2 AZ và security group), ec2 (tạo máy chủ web dùng sẵn LabInstanceProfile của Learner Lab) và alb (bộ cân bằng tải cổng 80).
- Cấu hình thư mục infra lưu state tập trung trên S3 bucket tf-state-tai, khóa state qua bảng DynamoDB tf-locks và gắn tag Project, Owner cho tài nguyên.
- Tạo và chạy triển khai 2 workspace dev và prod trên cùng bộ code, kiểm tra trên S3 đã tách riêng 2 file state của từng môi trường.
- Mở DNS của ALB trên trình duyệt kiểm tra trang web phản hồi luân phiên từ 2 AZ (us-east-1a và us-east-1b); mở 2 phiên Terraform chạy cùng lúc trên một workspace để kiểm tra DynamoDB chặn ghi đè đồng thời (báo lỗi Error acquiring the state lock).
- Chạy terraform destroy xóa toàn bộ tài nguyên EC2, ALB, VPC của cả 2 workspace sau khi chụp xong bằng chứng để tiết kiệm credit, giữ lại S3 và DynamoDB cho tuần 3.

## 2. Công việc và số giờ của từng thành viên

| Thành viên | MSSV | Vai trò | Công việc thực hiện trong tuần 2 | Số giờ |
| :--- | :--- | :--- | :--- | :---: |
| Phạm Tấn Tài | 24110321 | Trưởng nhóm | Viết module vpc và alb (3.5h); cấu hình backend S3 + DynamoDB và chia biến cho 2 workspace dev/prod trong thư mục infra (2h); chạy deploy thực tế, phối hợp test khóa state và chạy destroy dọn tài nguyên (2.5h); tổng hợp bằng chứng và viết báo cáo tuần 2 (0.5h) | 8.5 giờ |
| Trương Anh Kiệt | 24110267 | Thành viên | Viết module ec2 và script khởi tạo trang web hiển thị thông tin máy chủ (3.5h); kiểm tra kết nối ALB xuống EC2 và test chia tải qua 2 AZ trên trình duyệt (2.5h); phối hợp chạy phiên Terraform thứ 2 kiểm tra đồng bộ remote state và chụp bằng chứng khóa LockID trên DynamoDB (3h) | 9 giờ |

## 3. Danh sách commit trong tuần 2 trên GitHub

Repo chính: https://github.com/Kazesalsa/terraform_aws

- [3e53496](https://github.com/Kazesalsa/terraform_aws/commit/3e53496) (13/12/2026) - implement vpc module with public subnets and security groups
- [8ce8c4b](https://github.com/Kazesalsa/terraform_aws/commit/8ce8c4b) (14/12/2026) - implement ec2 module with al2023 ami and user data
- [e38a92f](https://github.com/Kazesalsa/terraform_aws/commit/e38a92f) (15/12/2026) - implement alb module with target group and health check
- [de818b1](https://github.com/Kazesalsa/terraform_aws/commit/de818b1) (16/12/2026) - configure infra s3 backend and dev prod workspaces
- [d3ef254](https://github.com/Kazesalsa/terraform_aws/commit/d3ef254) (17/12/2026) - add week 2 test scripts and update readme
- [8df641e](https://github.com/Kazesalsa/terraform_aws/commit/8df641e) (17/12/2026) - add week 2 report draft
- [52cff63](https://github.com/Kazesalsa/terraform_aws/commit/52cff63) (17/12/2026) - add week 2 evidence screenshots and logs

## 4. Bằng chứng triển khai tuần 2 (evidence/week-2/)

Các ảnh chụp và log hiển thị Account ID (291512152185), Region (us-east-1) và thời gian thực hiện:

- Thư mục tổng hợp: https://github.com/Kazesalsa/terraform_aws/tree/main/evidence/week-2
- Log triển khai dev/prod và kiểm tra cân bằng tải: [week2_deploy_verify.log](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-2/week2_deploy_verify.log)
- Log kiểm tra khóa state đồng thời trên DynamoDB: [dynamodb_lock_test.log](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-2/dynamodb_lock_test.log)
- Log chạy terraform destroy dọn tài nguyên: [week2_destroy.log](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-2/week2_destroy.log)
- Ảnh S3 lưu tách riêng state của dev và prod: [01_s3_workspaces_state.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-2/01_s3_workspaces_state.png)
- Ảnh các máy EC2 và ALB đang chạy trên 2 AZ: [02_ec2_alb_console.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-2/02_ec2_alb_console.png)
- Ảnh mở DNS của ALB phản hồi từ us-east-1a: [03_alb_browser_az1a.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-2/03_alb_browser_az1a.png)
- Ảnh tải lại trang ALB chuyển sang us-east-1b: [04_alb_browser_az1b.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-2/04_alb_browser_az1b.png)
- Ảnh bảng DynamoDB tf-locks đang giữ bản ghi khóa LockID: [05_dynamodb_active_lock.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-2/05_dynamodb_active_lock.png)
- Ảnh phiên thứ 2 bị chặn với lỗi Error acquiring the state lock: [06_cli_lock_blocked.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-2/06_cli_lock_blocked.png)
- Ảnh chạy terraform destroy xóa tài nguyên cuối buổi: [07_cli_destroy_cleanup.png](https://github.com/Kazesalsa/terraform_aws/blob/main/evidence/week-2/07_cli_destroy_cleanup.png)

## 5. Kế hoạch tuần 3 (19/12 - 25/12/2026)

- Thiết lập giám sát cơ bản với Amazon CloudWatch cho EC2 và ALB.
- Kiểm tra lại cấu hình bảo mật, thử nghiệm khôi phục phiên bản state trên S3 và phát hiện sai lệch hạ tầng (drift).
- Cấu hình kiểm tra cú pháp code Terraform tự động khi đẩy lên GitHub.
