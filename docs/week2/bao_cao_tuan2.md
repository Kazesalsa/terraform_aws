# Báo cáo tuần 2

- Đề tài: Terraform on AWS Learner Lab: State Management on S3 with DynamoDB Locking
- Lớp: CLCO332779_01UTExMC
- GVHD: ThS. Huỳnh Xuân Phụng
- Thời gian: 12/12/2026 - 18/12/2026 (bổ sung theo góp ý GVHD ngày 19/12 - 20/12/2026)
- Thành viên: Phạm Tấn Tài (24110321 - Trưởng nhóm), Trương Anh Kiệt (24110267)
- Repository GitHub: https://github.com/Kazesalsa/terraform_aws
- Thư mục bằng chứng tuần 2: https://github.com/Kazesalsa/terraform_aws/tree/main/evidence/week-2

## 1. Nội dung công việc đã thực hiện trong tuần 2

Trong tuần 2, nhóm đã viết các module hạ tầng chính bằng Terraform, kết nối vào S3 và DynamoDB đã tạo ở tuần 1, chạy kiểm thử trên AWS Learner Lab (region us-east-1) và hoàn thiện khung so sánh với AWS CloudFormation:

- Viết 3 module tách riêng trong thư mục modules gồm vpc (tạo mạng, subnet trên 2 AZ và security group), ec2 (tạo máy chủ web dùng sẵn LabInstanceProfile của Learner Lab) và alb (bộ cân bằng tải cổng 80).
- Cấu hình thư mục infra lưu state tập trung trên S3 bucket tf-state-tai, khóa state qua bảng DynamoDB tf-locks và gắn tag Project, Owner cho tài nguyên.
- Tạo và chạy triển khai 2 workspace dev và prod trên cùng bộ code, kiểm tra trên S3 đã tách riêng 2 file state của từng môi trường.
- Mở DNS của ALB trên trình duyệt kiểm tra trang web phản hồi luân phiên từ 2 AZ (us-east-1a và us-east-1b); mở 2 phiên Terraform chạy cùng lúc trên một workspace để kiểm tra DynamoDB chặn ghi đè đồng thời (báo lỗi Error acquiring the state lock).
- Chạy terraform destroy xóa toàn bộ tài nguyên EC2, ALB, VPC của cả 2 workspace sau khi chụp xong bằng chứng để tiết kiệm credit, giữ lại S3 và DynamoDB cho tuần 3.
- Hoàn thiện tài liệu khung so sánh Terraform với AWS CloudFormation tại file [docs/terraform-vs-cloudformation.md](https://github.com/Kazesalsa/terraform_aws/blob/main/docs/terraform-vs-cloudformation.md) (Trương Anh Kiệt phụ trách).

## 2. Khung so sánh Terraform và AWS CloudFormation

Tài liệu chi tiết (khoảng 1 trang kèm bảng đối chiếu và ví dụ cú pháp): [docs/terraform-vs-cloudformation.md](https://github.com/Kazesalsa/terraform_aws/blob/main/docs/terraform-vs-cloudformation.md)

Tóm tắt 4 điểm đối chiếu chính:

- Cách khai báo: Terraform dùng ngôn ngữ HCL ngắn gọn, dễ chia thành các thư mục module độc lập (modules/vpc, modules/ec2, modules/alb) và hỗ trợ sẵn vòng lặp, biến điều kiện; CloudFormation dùng YAML hoặc JSON dài hơn và khi tách nhỏ phải quản lý qua Nested Stacks lưu trên S3.
- Quản lý State: CloudFormation giấu hoàn toàn trạng thái bên trong Stack do AWS tự quản lý, người dùng không truy cập trực tiếp vào file state; Terraform xuất trạng thái tường minh ra file terraform.tfstate nên khi làm nhóm 2 người cần đặt trên S3 remote backend (tf-state-tai) kèm Versioning và mã hóa để đồng bộ.
- Cơ chế Locking: CloudFormation tự khóa ngầm ở cấp Stack khi đang ở trạng thái IN_PROGRESS; Terraform cấu hình khóa phân tán tường minh qua bảng DynamoDB (tf-locks, khóa LockID), giúp quan sát rõ thông tin người giữ khóa và chặn ngay phiên chạy trùng với lỗi Error acquiring the state lock.
- Mức độ phù hợp với đề tài: CloudFormation tiện khi chỉ dùng thuần AWS và muốn hãng tự lo phần state, nhưng Terraform phù hợp trực tiếp với mục tiêu đề tài vì giúp nhóm nắm rõ cơ chế lưu trữ S3 state, khóa đồng thời trên DynamoDB, chia môi trường dev/prod bằng workspace trên cùng bộ code và xử lý linh hoạt các giới hạn quyền SCP trên AWS Learner Lab qua data source.

## 3. Nhật ký công việc theo ngày (Worklog tuần 2)

| Ngày | Thành viên | Vai trò | Công việc thực hiện | Số giờ |
| :--- | :--- | :--- | :--- | :---: |
| 12/12/2026 | Phạm Tấn Tài (24110321) | Trưởng nhóm | Thống nhất biến input/output giữa 3 module vpc, ec2, alb và cấu trúc thư mục infra | 1.5 giờ |
| 12/12/2026 | Trương Anh Kiệt (24110267) | Thành viên | Tìm hiểu cách CloudFormation quản lý Stack, State, Change Set và khóa cập nhật để đối chiếu với Terraform | 1.5 giờ |
| 13/12/2026 | Phạm Tấn Tài (24110321) | Trưởng nhóm | Viết module vpc gồm mạng VPC, 2 public subnet trên 2 AZ, Internet Gateway và tách security group | 2 giờ |
| 14/12/2026 | Trương Anh Kiệt (24110267) | Thành viên | Viết module ec2 gắn LabInstanceProfile và viết script khởi tạo trang web hiển thị thông tin máy chủ, AZ | 2.5 giờ |
| 15/12/2026 | Phạm Tấn Tài (24110321) | Trưởng nhóm | Viết module alb gồm Application Load Balancer, target group kiểm tra /health và listener cổng 80 | 1.5 giờ |
| 16/12/2026 | Phạm Tấn Tài (24110321) | Trưởng nhóm | Cấu hình infra/backend.tf nối về S3 tf-state-tai + DynamoDB tf-locks và chia cấu hình cho 2 workspace dev/prod | 1.5 giờ |
| 16/12/2026 | Trương Anh Kiệt (24110267) | Thành viên | Kiểm tra ghép nối module EC2 với ALB và soạn khung nội dung so sánh Terraform với CloudFormation | 1.5 giờ |
| 17/12/2026 | Phạm Tấn Tài (24110321) | Trưởng nhóm | Chạy deploy thực tế 2 workspace dev/prod trên Learner Lab, chạy destroy cuối buổi và tổng hợp báo cáo | 2 giờ |
| 17/12/2026 | Trương Anh Kiệt (24110267) | Thành viên | Mở DNS của ALB kiểm tra chia tải qua 2 AZ, chạy phiên Terraform thứ 2 test khóa LockID trên DynamoDB và chụp bằng chứng | 2.5 giờ |
| 19/12 - 20/12/2026 | Trương Anh Kiệt (24110267) | Thành viên | Hoàn thiện file docs/terraform-vs-cloudformation.md đẩy lên repo và bổ sung worklog theo ngày, mục khai báo AI theo góp ý GVHD | 1 giờ |

Tổng số giờ làm việc: Phạm Tấn Tài (24110321): 8.5 giờ | Trương Anh Kiệt (24110267): 9 giờ.

## 4. Danh sách commit trên GitHub

Repo chính: https://github.com/Kazesalsa/terraform_aws

Các commit triển khai trong khung tuần 2:
- [3e53496](https://github.com/Kazesalsa/terraform_aws/commit/3e53496) (13/12/2026) - implement vpc module with public subnets and security groups
- [8ce8c4b](https://github.com/Kazesalsa/terraform_aws/commit/8ce8c4b) (14/12/2026) - implement ec2 module with al2023 ami and user data
- [e38a92f](https://github.com/Kazesalsa/terraform_aws/commit/e38a92f) (15/12/2026) - implement alb module with target group and health check
- [de818b1](https://github.com/Kazesalsa/terraform_aws/commit/de818b1) (16/12/2026) - configure infra s3 backend and dev prod workspaces
- [d3ef254](https://github.com/Kazesalsa/terraform_aws/commit/d3ef254) (17/12/2026) - add week 2 test scripts and update readme
- [8df641e](https://github.com/Kazesalsa/terraform_aws/commit/8df641e) (17/12/2026) - add week 2 report draft
- [52cff63](https://github.com/Kazesalsa/terraform_aws/commit/52cff63) (17/12/2026) - add week 2 evidence screenshots and logs

Các commit bổ sung khung so sánh và cập nhật báo cáo theo nhận xét GVHD (Trương Anh Kiệt thực hiện):
- [8ffe8af](https://github.com/Kazesalsa/terraform_aws/commit/8ffe8af) (19/12/2026) - add terraform vs cloudformation comparison doc
- [316f059](https://github.com/Kazesalsa/terraform_aws/commit/316f059) (19/12/2026) - add syntax example to comparison doc and update readme

## 5. Tài liệu và bằng chứng triển khai (docs/ và evidence/week-2/)

Các ảnh chụp và log hiển thị Account ID (291512152185), Region (us-east-1) và thời gian thực hiện:

- Khung so sánh Terraform và CloudFormation: [terraform-vs-cloudformation.md](https://github.com/Kazesalsa/terraform_aws/blob/main/docs/terraform-vs-cloudformation.md)
- Thư mục bằng chứng tổng hợp: https://github.com/Kazesalsa/terraform_aws/tree/main/evidence/week-2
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

## 6. Khai báo công cụ AI

- Công cụ sử dụng: Google Gemini (đã khai báo chi tiết 2 mục trên hệ thống).
- Mức độ sử dụng: nhóm dùng AI ở mức tham khảo cách truyền biến input/output giữa 3 module (vpc, ec2, alb), gợi ý cách chia biến môi trường theo terraform.workspace và rà soát lỗi cú pháp khi viết code (cách dùng count khi gắn danh sách EC2 vào target group và cách gọi token IMDSv2 lấy metadata trên Amazon Linux 2023).
- Phần nhóm tự viết và tự thực hiện: tự viết và chỉnh sửa mã nguồn Terraform của các module và thư mục infra theo đúng sơ đồ mạng, quy ước tag Project/Owner và LabInstanceProfile trên AWS Learner Lab; tự cấu hình kết nối về S3 bucket tf-state-tai và bảng khóa DynamoDB tf-locks của nhóm; trực tiếp chạy triển khai cả 2 workspace dev/prod trên tài khoản Learner Lab, tự mở 2 phiên chạy song song để kiểm chứng khóa LockID trên DynamoDB, chụp bằng chứng, chạy destroy dọn sạch tài nguyên và tự biên soạn tài liệu so sánh Terraform với CloudFormation.

## 7. Kế hoạch tuần 3 (19/12 - 25/12/2026)

- Thiết lập giám sát cơ bản với Amazon CloudWatch cho EC2 và ALB (deploy lại hạ tầng từ module khi thực hành và dọn sạch cuối phiên).
- Kiểm tra lại cấu hình bảo mật, thử nghiệm khôi phục phiên bản state trên S3 và phát hiện sai lệch hạ tầng (drift detection).
- Cấu hình kiểm tra cú pháp code Terraform tự động khi đẩy lên GitHub và duy trì ghi nhận worklog chi tiết theo từng ngày.
