# Module: ALB (Application Load Balancer)

Khởi tạo bộ cân bằng tải lớp ứng dụng (ELB / ALB):
- **Internet-facing ALB** đặt trên 2 Public Subnets (`us-east-1a`, `us-east-1b`), gắn `alb-sg` (chỉ mở HTTP `:80`).
- **Target Group** kiểu `instance` cổng `80`, kiểm tra sức khỏe qua `GET /health` (`200 OK`, chu kỳ `15s`, `deregistration_delay = 30s` giúp dọn tài nguyên nhanh).
- **HTTP Listener (`:80`)** chuyển tiếp lưu lượng luân phiên tới các máy chủ EC2 đã đăng ký.
