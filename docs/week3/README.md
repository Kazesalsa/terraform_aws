# Thực hành tuần 3 trên AWS Learner Lab

Thực hiện trên workspace `dev` ở `us-east-1`. Xác nhận đúng tài khoản dùng chung của nhóm và thống nhất phiên thực hành với thành viên còn lại. Nếu workspace đã có tài nguyên đang được sử dụng, dừng trước khi apply và thống nhất cách thực hành với nhóm.

Mỗi thành viên có thể dùng session Learner Lab của mình. Đối với bài thử trên state tuần 2, người có quyền truy cập backend của nhóm chạy bài thử trong session của họ và chuyển ảnh hoặc log vào thư mục minh chứng. Dùng chung repo GitHub để chuyển mã và kết quả.

Khi dùng Vocareum, kiểm tra Account ID sau khi nạp thông tin xác thực CLI của phiên trong **AWS Details**. Danh tính mặc định của terminal có thể khác tài khoản AWS được cấp cho bài lab.

## Triển khai và giám sát

Từ thư mục gốc của repo, sau khi nạp AWS credentials tạm của Learner Lab vào phiên terminal:

```bash
date -u
aws sts get-caller-identity --region us-east-1 --query Account --output text
terraform -chdir=infra init -input=false
terraform -chdir=infra workspace select dev
terraform -chdir=infra state list
terraform -chdir=infra plan -var=enable_monitoring=true -out=week3-dev.tfplan
```

Kiểm tra workspace, các tài nguyên đang có trong state và nội dung plan trước khi apply. Với `dev` đang trống, plan dự kiến chỉ thêm tài nguyên.

```bash
terraform -chdir=infra apply week3-dev.tfplan
terraform -chdir=infra output -raw alb_url
```

Mở URL vừa in, gửi vài lượt truy cập và kiểm tra cả hai đích ALB ở trạng thái healthy. Mở dashboard `tf-lab-dev-monitoring` và danh sách CloudWatch Alarms (`ec2-web-*-high-cpu`, `alb-unhealthy-hosts`, `alb-elb-5xx`) trong CloudWatch. Chụp biểu đồ `CPUUtilization`, `RequestCount`, `HealthyHostCount` và trạng thái `OK` của các alarm sau khi có dữ liệu. EC2 basic monitoring lấy mẫu mỗi 5 phút. Biến `enable_monitoring` mặc định là `true` (có thể tắt bằng `-var=enable_monitoring=false`).

## Bảo mật, khôi phục state và drift

1. Trong AWS Console, kiểm tra inbound TCP/80 của EC2 chỉ tham chiếu security group của ALB. Kiểm tra EC2 yêu cầu IMDSv2, ổ EBS có mã hóa, bucket `tf-state-tai` có versioning, mã hóa và chặn truy cập công khai. Ghi lại kết quả thực tế.
2. Trong S3, bật **Show versions** trên object state của `dev`. Chọn một phiên bản cũ, ghi `Version ID` và khôi phục bản đó sang một key thử nghiệm riêng trong bucket. Xác minh bản sao truy cập được và dọn object thử nghiệm sau khi ghi nhận kết quả. Giữ state hiện hành ở nguyên key của từng workspace. Bằng chứng chỉ cần metadata và kết quả kiểm tra, tránh đưa nội dung state vào Git.
3. Trên AWS Console, đổi tạm tag `Name` của một EC2 do Terraform quản lý trong `dev`. Chạy `terraform -chdir=infra plan -refresh-only -var=enable_monitoring=true` để ghi nhận sai lệch. Đặt tag về đúng giá trị ban đầu rồi chạy lại cùng lệnh để kiểm tra kết quả. Chỉ chạy plan trong bước này.

## Kiểm tra tự động và dọn dẹp

- Workflow **Terraform checks** chạy khi push và khi mở hoặc cập nhật pull request. Lưu link tới lần chạy của commit tuần 3.
- Cuối phiên, khi đã xác nhận `dev` ban đầu không chứa tài nguyên của phiên khác, chạy `terraform -chdir=infra plan -destroy -var=enable_monitoring=true -out=week3-cleanup.tfplan`, rà soát tài nguyên cần xóa rồi chạy `terraform -chdir=infra apply week3-cleanup.tfplan`. Kiểm tra lại state và Console. Thực hiện trong `infra/` để giữ S3 và DynamoDB của nhóm.
- Lưu ảnh Console hoặc log CLI có Account ID, Region và thời gian. Không đưa credentials, tệp plan hoặc nội dung state vào Git.

## Worklog và báo cáo

Ghi theo từng ngày, tối thiểu 8 giờ mỗi thành viên mỗi tuần. Điền từ công việc và số giờ thực tế.

| Ngày | Thành viên | Vai trò | Công việc thực hiện | Số giờ | Commit hoặc minh chứng |
| --- | --- | --- | --- | --- | --- |
| | | | | | |

Trong báo cáo tuần 3, ghi kết quả từng bài thử, giới hạn quyền nếu gặp, link GitHub Actions, bằng chứng dọn tài nguyên và các phần có AI hỗ trợ. Hạn nộp trên cổng HCMUTE là **15:00 ngày 25/12/2026**.
