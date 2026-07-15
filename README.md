# Sân Bóng Hoa Sen — Hệ thống Quản lý & Đặt lịch Sân Bóng

Ứng dụng Java Servlet/JSP theo mô hình MVC, chạy trên **Tomcat 10** và **SQL Server**.

## Công nghệ

- Java Servlet + JSP, JDBC
- SQL Server, Bootstrap 5, Font Awesome, Fetch API (AJAX)
- CSS Grid lịch đặt sân, Bootstrap Modal

## Chạy dự án (IntelliJ IDEA)

1. Chạy script `database/football_booking.sql` trong SSMS (tạo DB `QuanLySanBong` + dữ liệu mẫu 8 sân).
2. Cấu hình SQL Server: mặc định `sa` / `123456` tại `localhost:1433`.
   - Hoặc đặt biến môi trường `DB_URL`, `DB_USER`, `DB_PASSWORD`.
3. Import Maven project → JDK 17 → Deploy `FootballBooking:war exploded` lên Tomcat 10.
4. Truy cập: `http://localhost:8080/FootballBooking/home`

## Tài khoản Admin

| SĐT | Mật khẩu |
|-----|----------|
| 0900000000 | admin123 |

## Luồng đặt sân

1. Chọn ngày → lịch tải bằng **AJAX** (không reload trang).
2. Click ô **trắng** (trống) → mở **Modal** nhập Họ tên + SĐT.
3. Hệ thống tạo Khách hàng (mới/cũ), Lịch sân, Hóa đơn, CTHD.
4. Ô chuyển **vàng** (đang giữ chỗ) — đếm ngược **60 phút**.
5. Thanh toán cọc 200.000 VNĐ → ô chuyển **đỏ** (đã đặt).
6. Quá 60 phút chưa thanh toán → tự hủy, ô về **trắng**.

## 9 ca cố định / ngày (mỗi ca 2 giờ)

| Buổi | Ca | Giờ |
|------|-----|-----|
| Sáng | 1–3 | 06:00–12:00 |
| Chiều | 4–6 | 13:00–19:00 |
| Tối | 7–9 | 19:00–01:00 |

## Cấu trúc MVC

```
src/main/java/com/footballbooking/
├── controller/   Servlet (Booking, ScheduleApi, Admin, Invoice...)
├── service/      Nghiệp vụ
├── repository/   DAO JDBC
├── model/        Entity
├── config/       DB, ExpiryListener
├── filter/       Encoding, AdminAuth
└── utils/        Slots, JsonUtil
```
