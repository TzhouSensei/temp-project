package com.footballbooking.model;

import java.time.LocalDate;

/**
 * Các entity ánh xạ bảng CSDL — dùng cho mở rộng / tài liệu MVC.
 */
public final class Entities {
    private Entities() {}

    public static class KhachHang {
        public String maKh, hoTen, sdt, email;
    }

    public static class NhanVien {
        public String maNv, tenNv, sdt, chucVu, matKhau;
    }

    public static class San {
        public String maSan, tenSan, loaiSan, trangThai;
        public double giaTheoGio;
    }

    public static class LichSan {
        public String maLich, maSan, buoi, ca, gioBatDau, gioKetThuc, trangThai;
        public LocalDate ngayDat;
        public int soCa;
    }

    public static class DichVu {
        public String maDv, tenDv;
        public double donGia;
    }

    public static class HoaDon {
        public String maHd, maKh, maNv, trangThai;
        public double tongTien, tienCoc, soTienConLai;
    }

    public static class CTHD {
        public int maCthd;
        public String maHd, maLich, maDv;
        public int soLuong;
        public double donGia, thanhTien;
    }
}
