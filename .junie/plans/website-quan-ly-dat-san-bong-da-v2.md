---
sessionId: session-260712-000247-rajg
---

# Plan: Sân bóng Hoa Sen - Giao diện Blue Theme & Hoàn thiện hệ thống

## Giải đáp câu hỏi của bạn
### 1. Thông tin đặt sân (Người dùng)
- **Họ và tên**: Tên khách hàng (VD: Nguyễn Văn An).
- **Số điện thoại**: Số liên hệ (VD: 0912345678).
Hệ thống sẽ tự động tạo hóa đơn và mã QR để khách thanh toán cọc 200k.

### 2. Thông tin trong trang Quản trị (Admin)
Khi thêm mới hoặc chỉnh sửa trong Admin, bạn nên nhập theo các ví dụ sau:
- **Quản lý Sân**:
    - *Mã Sân*: `S07` (Mã không trùng).
    - *Tên Sân*: `Sân 7` hoặc `Sân VIP 2`.
    - *Loại Sân*: `Sân 7` hoặc `Sân 5`.
    - *Giá/Giờ*: `450000` (Chỉ nhập số).
    - *Trạng Thái*: `CÒN TRỐNG` hoặc `BẢO TRÌ`.
- **Quản lý Dịch Vụ**:
    - *Mã DV*: `DV11`.
    - *Tên DV*: `Nước bù khoáng`.
    - *Đơn Giá*: `20000`.
- **Quản lý Nhân Viên**:
    - *Mã NV*: `NV006`.
    - *Tên NV*: `Trần Văn Cảnh`.
    - *Số Điện Thoại*: `0933445566`.
    - *Chức Vụ*: `Nhân viên` hoặc `Quản lý`.
- **Quản lý Khách Hàng**:
    - *Mã KH*: `KH012`.
    - *Họ Tên*: `Lê Văn Dũng`.
    - *Số Điện Thoại*: `0944556677`.

## Requirements
### Overview & Goals
Cập nhật thông tin đăng nhập Admin chính thức: SĐT `0365365113` và mật khẩu `1`. Khắc phục triệt để lỗi không nhận thông tin khi nhập form bằng cách chuẩn hóa bảng mã UTF-8. Thiết lập giá sân cố định 600.000 VNĐ cho mỗi ca 2 tiếng và tích hợp mã QR VietQR cho khoản đặt cọc 200.000 VNĐ. Đặc biệt, chuyển đổi toàn bộ giao diện ứng dụng sang tông màu xanh nước biển (Blue Theme) để tăng tính chuyên nghiệp.

### Scope
- **In Scope**:
    - **Blue Theme Transformation**: Thay đổi màu chủ đạo từ xanh lá sang xanh nước biển.
    - **Fix Form Input**: Đảm bảo tất cả dữ liệu từ form (đặt sân, đăng nhập, quản trị) được nhận đúng qua UTF-8.
    - **Admin Security**: Cập nhật tài khoản Admin `0365365113`/`1` và khôi phục cơ chế bảo mật cho khu vực `/admin/*`.
    - **Pricing Standardization**: Đặt giá sân 300.000 VNĐ/giờ (600.000 VNĐ/ca 2h).
    - **Virtual Invoice & QR**: Hiển thị hóa đơn ảo với mã QR VietQR cho 200k tiền cọc.
    - **Countdown 60m**: Duy trì thời gian giữ sân 1 tiếng và tự động hủy nếu quá hạn.
- **Out of Scope**:
    - Kết nối API ngân hàng thực tế (sử dụng Webhook/API thật).

## Technical Design
### Architecture Diagram
```mermaid
graph TD
    User[Người dùng] -->|Đặt sân| Booking[BookingServlet]
    Booking -->|Tạo KH/HĐ/Lịch| Repo[BookingRepository]
    Repo -->|INSERT| DB[(SQL Server)]
    Repo -->|HD001| Booking
    Booking -->|Redirect| Invoice[invoice.jsp]
    Invoice -->|VietQR API| QR[Mã QR Thanh toán]
    Invoice -->|Timer 60m| User
    User -->|Xác nhận thanh toán| Pay[InvoiceServlet]
    Pay -->|Cập nhật trạng thái| Repo
    DB -->|Quét hết hạn 60p| Expire[Expire Task]
```

### Key Decisions
1. **Blue Theme Concept**: Sử dụng bảng màu Blue Material (#1976D2) làm chủ đạo, thay thế cho Green (#2e7d32) cũ.
2. **UTF-8 Encoding**: Ép kiểu `UTF-8` cho tất cả các request POST trong các Servlet để giải quyết lỗi không nhận dữ liệu form.
3. **Admin Account Migration**: Tự động cập nhật tài khoản Admin chính trong `BookingRepository` static block.
4. **VietQR Integration**: Tích hợp mã QR sinh tự động từ VietQR cho số tiền cọc 200.000 VNĐ.
5. **Pricing Uniformity**: Đặt giá `300.000` VNĐ/giờ cho tất cả các sân.

### Proposed Changes
- **Database & Migration**:
    - `BookingRepository.java`: Cập nhật Admin `0365365113`/`1` và giá sân 300.000đ.
    - `init_database.sql`: Cập nhật dữ liệu mẫu tương ứng.
- **Backend (Fix Form & Security)**:
    - `AdminLoginServlet.java`, `ScheduleApiServlet.java`, `AdminCrudServlet.java`, `InvoiceServlet.java`: Thêm `req.setCharacterEncoding("UTF-8")`.
    - `AdminAuthFilter.java`: Khôi phục kiểm tra session.
- **Frontend (UI Theme)**:
    - `style.css`: Cập nhật `--primary` (#1976D2), `--primary-dark` (#1565C0), `--primary-light` (#E3F2FD) và các màu buổi (Sáng/Chiều/Tối).
    - `header.jspf`, `home.jsp`, `booking.jsp`, `invoice.jsp`, `admin/*.jsp`: Thay thế các class `bg-success`, `btn-success`, `text-success` bằng `bg-primary`, `btn-primary`, `text-primary`.
- **Frontend (Others)**:
    - `login.jsp`: Cập nhật Demo info thành `0365365113`/`1`.
    - `invoice.jsp`: Hiển thị ảnh QR VietQR cho số tiền 200.000 VNĐ.

## Testing
### Key Scenarios
- **Theme Color**: Kiểm tra header, nút bấm và bảng lịch đã chuyển sang màu xanh nước biển chưa.
- **Đăng nhập Admin**: Thử với `0365365113` / `1`.
- **Form Đặt Sân**: Nhập tên tiếng Việt và kiểm tra kết quả lưu vào DB.
- **Bảng giá**: Xác nhận tổng tiền hóa đơn là 600.000 VNĐ.
- **QR Code**: Đảm bảo ảnh QR hiện đúng số tiền và nội dung chuyển khoản.