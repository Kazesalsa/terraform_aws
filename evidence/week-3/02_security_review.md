# Rà soát bảo mật tuần 3

## 1. Kết quả đối chiếu mã nguồn

| Hạng mục | Cấu hình khai báo | Nguồn |
| :--- | :--- | :--- |
| Inbound của ALB | TCP/80 từ Internet (`0.0.0.0/0`). Phục vụ bài lab HTTP. | [modules/vpc/main.tf](../../modules/vpc/main.tf), [modules/alb/main.tf](../../modules/alb/main.tf) |
| Inbound của EC2 | Chỉ mở TCP/80 tham chiếu từ Security Group của ALB (`alb-sg`). Không mở SSH/HTTP công khai vào EC2. | [modules/vpc/main.tf](../../modules/vpc/main.tf), [modules/ec2/main.tf](../../modules/ec2/main.tf) |
| IAM Role / Profile | Dùng sẵn `LabInstanceProfile` của AWS Academy Learner Lab, không tạo IAM User/Role mới. | [modules/ec2/main.tf](../../modules/ec2/main.tf), [infra/variables.tf](../../infra/variables.tf) |
| Metadata & EBS EC2 | Bắt buộc IMDSv2 (`http_tokens = "required"`) và mã hóa ổ EBS gốc (`gp3`, `encrypted = true`). | [modules/ec2/main.tf](../../modules/ec2/main.tf) |
| S3 Remote State | Bật Versioning (`Enabled`), mã hóa mặc định SSE-S3 (`AES256`) và bật đủ 4 tùy chọn Block Public Access. | [bootstrap/main.tf](../../bootstrap/main.tf) |
| State Locking | Kết nối S3 remote backend ở `us-east-1`, bật mã hóa đường truyền (`encrypt = true`) và khóa đồng thời bằng DynamoDB `tf-locks`. | [infra/backend.tf](../../infra/backend.tf) |

## 2. Xác minh thực tế trên tài khoản nhóm (Account ID 291512152185 — us-east-1)

Thực hiện ngày 23/12/2026 lúc 10:41 UTC (17:41 giờ Việt Nam) trên đúng backend chung của nhóm (`tf-state-tai` + `tf-locks`), chi tiết trong [group-backend-verify.log](group-backend-verify.log):

- **EC2 IMDSv2 & IAM Profile:** Cả hai máy chủ `i-0548af849e0102018` (`us-east-1a`) và `i-06d0f9419022a72b0` (`us-east-1b`) đều có `HttpTokens = required` và gắn `arn:aws:iam::291512152185:instance-profile/LabInstanceProfile`.
- **EBS Encryption:** Cả hai ổ đĩa gốc `vol-005db12aee060b3ff` và `vol-093e59bcb3b3ff4f2` (`gp3`, 10 GB) đều trả về `Encrypted = True`.
- **Security Groups:** `tf-lab-dev-alb-sg` (`sg-02e1f1a29d5355441`) nhận HTTP cổng 80 từ `0.0.0.0/0`; `tf-lab-dev-ec2-sg` (`sg-03ea7cd92e326d6b3`) không có rule CIDR công khai, chỉ nhận cổng 80 từ `sg-02e1f1a29d5355441`.
- **Bucket gốc `tf-state-tai`:** Versioning ở trạng thái `Enabled` (lưu giữ liên tục lịch sử phiên bản từ Tuần 2 sang Tuần 3, xem [10_s3_versions.png](10_s3_versions.png)), mã hóa mặc định `SSEAlgorithm = AES256`, và cả 4 cờ Block Public Access (`BlockPublicAcls`, `IgnorePublicAcls`, `BlockPublicPolicy`, `RestrictPublicBuckets`) đều là `true`.

## 3. Xác minh độc lập trên tài khoản Learner Lab của thành viên (Account ID 679611344929 — us-east-1)

Thực hiện ngày 23/12/2026 lúc 06:51 UTC bởi Trương Anh Kiệt khi kiểm thử chéo tách biệt quyền truy cập (xem [02_security_drift.jpg](02_security_drift.jpg) và [aws-backend-access.log](aws-backend-access.log)):

- Tài khoản khác (`679611344929`) gọi `HeadBucket` vào `tf-state-tai` của tài khoản `291512152185` bị từ chối với mã `403 Forbidden`, xác nhận bucket state không bị lộ quyền truy cập công khai sang tài khoản ngoài.
- Khi triển khai độc lập cùng mã nguồn Terraform lên tài khoản `679611344929`, các kiểm tra IMDSv2 (`required`), mã hóa EBS (`True`), tham chiếu Security Group và Block Public Access đều đạt đồng nhất.
