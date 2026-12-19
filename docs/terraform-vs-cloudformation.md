# Khung so sánh Terraform và AWS CloudFormation

- Đề tài: Terraform on AWS Learner Lab: State Management on S3 with DynamoDB Locking
- Nhóm thực hiện: Phạm Tấn Tài (24110321), Trương Anh Kiệt (24110267)
- Phụ trách biên soạn: Trương Anh Kiệt (24110267)

## 1. Bảng đối chiếu tổng quan

| Tiêu chí | Terraform (HashiCorp) | AWS CloudFormation |
| :--- | :--- | :--- |
| Phạm vi nền tảng | Đa đám mây (AWS, Azure, GCP, on-premise...) thông qua hệ thống Provider | Chỉ dành riêng cho hệ sinh thái AWS |
| Ngôn ngữ khai báo | Ngôn ngữ HCL (HashiCorp Configuration Language) ngắn gọn, dễ đọc | Định dạng YAML hoặc JSON, cú pháp dài hơn khi nhiều tài nguyên |
| Tổ chức tái sử dụng | Chia thành các thư mục Module độc lập (input variables, outputs) | Chia qua Nested Stacks hoặc CloudFormation Modules |
| Lưu trữ trạng thái (State) | Lưu thành file terraform.tfstate (local hoặc đẩy lên S3 remote backend) | AWS tự lưu và quản lý ngầm bên trong dịch vụ CloudFormation Stack |
| Khóa đồng thời (Locking) | Người dùng tự cấu hình qua bảng DynamoDB (khóa LockID) hoặc S3 lockfile | AWS tự động khóa Stack khi đang ở trạng thái IN_PROGRESS |
| Xem trước thay đổi | Chạy lệnh terraform plan đối chiếu trực tiếp code, state và hạ tầng thật | Tạo Change Set trên Stack trước khi bấm Execute |
| Tách môi trường (dev/prod) | Dùng Terraform Workspaces lưu tách đường dẫn state trên cùng bộ code | Tạo nhiều Stack riêng biệt truyền Parameters khác nhau hoặc dùng StackSets |
| Xử lý khi gặp lỗi triển khai | Dừng tại tài nguyên bị lỗi, giữ nguyên phần đã tạo để sửa code chạy tiếp | Mặc định tự động Rollback toàn bộ Stack về trạng thái ổn định trước đó |

## 2. Phân tích chi tiết theo 4 khía cạnh trọng tâm

### 2.1. Cách khai báo và tổ chức mã nguồn

Terraform sử dụng ngôn ngữ khai báo HCL hướng tài nguyên với cú pháp gọn, hỗ trợ sẵn biểu thức điều kiện, vòng lặp (count, for_each) và hàm xử lý chuỗi/mạng. Việc gom nhóm hạ tầng thành các module riêng biệt như modules/vpc, modules/ec2, modules/alb rất trực quan: mỗi module chỉ là một thư mục gồm các file khai báo biến đầu vào, tài nguyên và giá trị đầu ra.

AWS CloudFormation khai báo hạ tầng bằng file mẫu YAML hoặc JSON theo các mục cố định (Parameters, Mappings, Resources, Outputs) kèm các hàm nội tại như Ref, Fn::GetAtt, Fn::Sub. Khi hệ thống lớn cần tách nhỏ, CloudFormation dùng Nested Stacks (phải đẩy template con lên S3 trước rồi gọi lại từ Stack cha), nên thao tác chỉnh sửa cục bộ thường dài hơn so với gọi module trực tiếp trong Terraform.

Ví dụ đối chiếu nhanh khi khai báo một VPC kèm tag môi trường:

```hcl
# Terraform (HCL)
resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  tags = { Name = "${var.project_prefix}-${terraform.workspace}-vpc" }
}
```

```yaml
# AWS CloudFormation (YAML)
Resources:
  AppVPC:
    Type: AWS::EC2::VPC
    Properties:
      CidrBlock: !Ref VpcCidr
      EnableDnsHostnames: true
      Tags:
        - Key: Name
          Value: !Sub "${ProjectPrefix}-${Environment}-vpc"
```

### 2.2. Cơ chế quản lý trạng thái (State Management)

Điểm khác biệt cốt lõi nhất giữa hai công cụ nằm ở cách quản lý state:

- Với CloudFormation, trạng thái của các tài nguyên nằm hoàn toàn bên trong dịch vụ của AWS dưới dạng một Stack. Nhóm phát triển không cần tạo nơi lưu trữ state nhưng cũng không thể xem hay can thiệp trực tiếp vào cấu trúc file state bên dưới.
- Với Terraform, toàn bộ ánh xạ giữa mã nguồn và ID tài nguyên thật trên AWS được ghi tường minh ra file JSON terraform.tfstate. Khi làm việc nhóm 2 người, nếu để file state ở máy cá nhân sẽ gây lệch trạng thái ngay lập tức, do đó bắt buộc phải cấu hình Remote Backend trên Amazon S3 (như bucket tf-state-tai của nhóm) kết hợp bật Versioning để lưu lịch sử phiên bản và mã hóa SSE-S3 để bảo mật thông tin hạ tầng.

### 2.3. Cơ chế khóa trạng thái (State Locking)

Khi hai thành viên cùng cập nhật một hạ tầng tại cùng một thời điểm:

- CloudFormation xử lý tự động ở phía máy chủ AWS: ngay khi một người chạy cập nhật, Stack chuyển sang trạng thái UPDATE_IN_PROGRESS và từ chối mọi yêu cầu cập nhật khác vào cùng Stack đó cho đến khi hoàn tất.
- Terraform tách riêng phần lưu trữ (S3) và phần khóa phân tán (DynamoDB). Khi cấu hình bảng DynamoDB (như bảng tf-locks với khóa chính LockID), trước mỗi lệnh ghi state, Terraform thực hiện thao tác PutItem có điều kiện lên DynamoDB. Nếu bản ghi LockID đã tồn tại, phiên chạy thứ hai bị chặn ngay với lỗi Error acquiring the state lock kèm tên người đang giữ khóa và thời điểm tạo khóa. Cách làm này giúp nhóm quan sát trực tiếp được vòng đời giữ khóa và nhả khóa của hệ thống phân tán.

### 2.4. Mức độ phù hợp với đề tài

CloudFormation phù hợp khi dự án chỉ chạy thuần trên AWS, muốn tận dụng sẵn cơ chế quản lý Stack và tự động rollback của hãng mà không phải dựng trước tầng bootstrap (S3 + DynamoDB).

Tuy nhiên, đối với đề tài này, Terraform phù hợp hơn vì hai lý do chính:

1. Đúng trọng tâm học tập về quản lý State và làm việc nhóm IaC: Terraform cho thấy rõ cấu trúc file state trên S3, cách tách biệt state theo từng workspace (env:/dev/terraform.tfstate và env:/prod/terraform.tfstate) trên cùng một bộ mã nguồn, cũng như cơ chế khóa phân tán trên DynamoDB khi 2 thành viên thao tác song song.
2. Linh hoạt trong môi trường giới hạn quyền của AWS Learner Lab: khi một quyền lẻ bị chính sách SCP của Learner Lab chặn, Terraform cho phép kết hợp linh hoạt data source với tài nguyên sẵn có (như dùng sẵn LabInstanceProfile hoặc nhập thông tin S3 bucket qua data source) mà không làm rollback toàn bộ cụm tài nguyên. Ngoài ra, tư duy chia module và quản lý remote state của Terraform có thể áp dụng lại cho nhiều nền tảng cloud khác ngoài AWS.
