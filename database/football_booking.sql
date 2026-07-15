/* ============================================================
   Sân Bóng Hoa Sen — Script khởi tạo SQL Server
   Chạy file này trong SSMS trước khi deploy ứng dụng.
   ============================================================ */
IF DB_ID('QuanLySanBong') IS NULL
    CREATE DATABASE QuanLySanBong;
GO
USE QuanLySanBong;
GO

/* Xóa bảng cũ nếu cần tạo lại từ đầu (bỏ comment khi dev) */
/*
DROP TABLE IF EXISTS CTHD;
DROP TABLE IF EXISTS HoaDon;
DROP TABLE IF EXISTS LichSan;
DROP TABLE IF EXISTS DichVu;
DROP TABLE IF EXISTS KhachHang;
DROP TABLE IF EXISTS NhanVien;
DROP TABLE IF EXISTS San;
*/

IF OBJECT_ID('CTHD', 'U') IS NULL
BEGIN
    CREATE TABLE San (
        ma_san      VARCHAR(10)  PRIMARY KEY,
        ten_san     NVARCHAR(100) NOT NULL,
        loai_san    NVARCHAR(30)  NOT NULL,
        gia_theo_gio DECIMAL(18,2) NOT NULL CHECK (gia_theo_gio >= 0),
        trang_thai  NVARCHAR(20)  NOT NULL DEFAULT N'HOẠT ĐỘNG'
    );

    CREATE TABLE KhachHang (
        ma_kh   VARCHAR(10) PRIMARY KEY,
        ho_ten  NVARCHAR(100) NOT NULL,
        sdt     VARCHAR(15) NOT NULL UNIQUE,
        email   VARCHAR(100) NULL
    );

    CREATE TABLE NhanVien (
        ma_nv    VARCHAR(10) PRIMARY KEY,
        ten_nv   NVARCHAR(100) NOT NULL,
        sdt      VARCHAR(15) NOT NULL UNIQUE,
        chuc_vu  NVARCHAR(50) NOT NULL,
        mat_khau NVARCHAR(100) NOT NULL DEFAULT N'admin123'
    );

    CREATE TABLE LichSan (
        ma_lich      VARCHAR(10) PRIMARY KEY,
        ma_san       VARCHAR(10) NOT NULL REFERENCES San(ma_san),
        ngay_dat     DATE NOT NULL,
        buoi         NVARCHAR(20) NOT NULL,
        ca           NVARCHAR(30) NOT NULL,
        so_ca        TINYINT NOT NULL CHECK (so_ca BETWEEN 1 AND 9),
        gio_bat_dau  DATETIME NOT NULL,
        gio_ket_thuc DATETIME NOT NULL,
        trang_thai   NVARCHAR(20) NOT NULL DEFAULT N'CÒN TRỐNG',
        CONSTRAINT UQ_LichSan UNIQUE (ma_san, ngay_dat, so_ca)
    );

    CREATE TABLE DichVu (
        ma_dv   VARCHAR(10) PRIMARY KEY,
        ten_dv  NVARCHAR(100) NOT NULL,
        don_gia DECIMAL(18,2) NOT NULL CHECK (don_gia >= 0)
    );

    CREATE TABLE HoaDon (
        ma_hd           VARCHAR(10) PRIMARY KEY,
        ma_kh           VARCHAR(10) NOT NULL REFERENCES KhachHang(ma_kh),
        ma_nv           VARCHAR(10) NULL REFERENCES NhanVien(ma_nv),
        ngay_lap        DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        tong_tien       DECIMAL(18,2) NOT NULL,
        tien_coc        DECIMAL(18,2) NOT NULL DEFAULT 200000,
        so_tien_con_lai DECIMAL(18,2) NOT NULL,
        han_thanh_toan  DATETIME NOT NULL,
        trang_thai      NVARCHAR(30) NOT NULL DEFAULT N'CHƯA THANH TOÁN'
    );

    CREATE TABLE CTHD (
        ma_cthd    INT IDENTITY PRIMARY KEY,
        ma_hd      VARCHAR(10) NOT NULL REFERENCES HoaDon(ma_hd),
        ma_lich    VARCHAR(10) NOT NULL REFERENCES LichSan(ma_lich),
        ma_dv      VARCHAR(10) NULL REFERENCES DichVu(ma_dv),
        so_luong   INT NOT NULL DEFAULT 1,
        don_gia    DECIMAL(18,2) NOT NULL,
        thanh_tien DECIMAL(18,2) NOT NULL
    );

    /* --- Dữ liệu mẫu: 4 sân --- */
    INSERT INTO San (ma_san, ten_san, loai_san, gia_theo_gio, trang_thai) VALUES
    ('S01', N'Sân 1',    N'Sân 5 người',  400000, N'HOẠT ĐỘNG'),
    ('S02', N'Sân 2',    N'Sân 7 người',  500000, N'HOẠT ĐỘNG'),
    ('S03', N'Sân 3',    N'Sân 7 người',  500000, N'HOẠT ĐỘNG'),
    ('S04', N'Sân 4',    N'Sân 11 người', 600000, N'HOẠT ĐỘNG');

    INSERT INTO NhanVien (ma_nv, ten_nv, sdt, chuc_vu, mat_khau) VALUES
    ('NV001', N'Quản trị viên', '0900000000', N'Admin', N'admin123'),
    ('NV002', N'Quản trị viên 2', '0365365113', N'Admin', N'1');

    INSERT INTO DichVu (ma_dv, ten_dv, don_gia) VALUES
    ('DV001', N'Nước suối', 10000),
    ('DV002', N'Áo bib', 30000),
    ('DV003', N'Bóng thi đấu', 50000);
END
GO

/* Migration cho DB đã tồn tại */
IF COL_LENGTH('LichSan', 'buoi') IS NULL ALTER TABLE LichSan ADD buoi NVARCHAR(20) NULL;
IF COL_LENGTH('LichSan', 'ngay_dat') IS NULL ALTER TABLE LichSan ADD ngay_dat DATE NULL;
IF COL_LENGTH('LichSan', 'so_ca') IS NULL ALTER TABLE LichSan ADD so_ca TINYINT NULL;
IF COL_LENGTH('HoaDon', 'han_thanh_toan') IS NULL ALTER TABLE HoaDon ADD han_thanh_toan DATETIME NULL;
IF COL_LENGTH('HoaDon', 'tien_coc') IS NULL ALTER TABLE HoaDon ADD tien_coc DECIMAL(18,2) NOT NULL DEFAULT 200000;
IF COL_LENGTH('HoaDon', 'so_tien_con_lai') IS NULL ALTER TABLE HoaDon ADD so_tien_con_lai DECIMAL(18,2) NOT NULL DEFAULT 0;
IF COL_LENGTH('NhanVien', 'mat_khau') IS NULL ALTER TABLE NhanVien ADD mat_khau NVARCHAR(100) NOT NULL DEFAULT N'admin123';
GO

PRINT N'CSDL QuanLySanBong sẵn sàng.';
GO
