CREATE DATABASE QuanLySanBong;
GO

USE QuanLySanBong;
GO

--========================
-- Bảng Khách Hàng
--========================
CREATE TABLE KhachHang
(
    ma_kh VARCHAR(10) PRIMARY KEY,
    ho_ten NVARCHAR(100) NOT NULL,
    sdt VARCHAR(15),
    email VARCHAR(100)
);

--========================
-- Bảng Nhân Viên
--========================
CREATE TABLE NhanVien
(
    ma_nv VARCHAR(10) PRIMARY KEY,
    ten_nv NVARCHAR(100) NOT NULL,
    sdt VARCHAR(15),
    chuc_vu NVARCHAR(50)
);

--========================
-- Bảng Sân
--========================
CREATE TABLE San
(
    ma_san VARCHAR(10) PRIMARY KEY,
    ten_san NVARCHAR(100) NOT NULL,
    loai_san NVARCHAR(50),
    gia_theo_gio DECIMAL(18,2),
    trang_thai NVARCHAR(30)
);

--========================
-- Bảng Dịch Vụ
--========================
CREATE TABLE DichVu
(
    ma_dv VARCHAR(10) PRIMARY KEY,
    ten_dv NVARCHAR(100) NOT NULL,
    don_gia DECIMAL(18,2)
);

--========================
-- Bảng Lịch Sân
--========================
CREATE TABLE LichSan
(
    ma_lich VARCHAR(10) PRIMARY KEY,
    ma_san VARCHAR(10) NOT NULL,
    ca NVARCHAR(20),
    gio_bat_dau DATETIME,
    gio_ket_thuc DATETIME,
    trang_thai NVARCHAR(30),

    CONSTRAINT FK_LichSan_San
        FOREIGN KEY(ma_san)
        REFERENCES San(ma_san)
);

--========================
-- Bảng Hóa Đơn
--========================
CREATE TABLE HoaDon
(
    ma_hd VARCHAR(10) PRIMARY KEY,
    ma_kh VARCHAR(10) NOT NULL,
    ma_nv VARCHAR(10) NOT NULL,
    ngay_lap DATETIME DEFAULT GETDATE(),
    tong_tien DECIMAL(18,2),
    trang_thai NVARCHAR(30),

    CONSTRAINT FK_HoaDon_KhachHang
        FOREIGN KEY(ma_kh)
        REFERENCES KhachHang(ma_kh),

    CONSTRAINT FK_HoaDon_NhanVien
        FOREIGN KEY(ma_nv)
        REFERENCES NhanVien(ma_nv)
);

--========================
-- Bảng Chi Tiết Hóa Đơn
--========================
CREATE TABLE CTHD
(
    ma_cthd INT IDENTITY(1,1) PRIMARY KEY,
    ma_hd VARCHAR(10) NOT NULL,
    ma_lich VARCHAR(10) NOT NULL,
    ma_dv VARCHAR(10),
    so_luong INT DEFAULT 1,
    don_gia DECIMAL(18,2),
    thanh_tien DECIMAL(18,2),

    CONSTRAINT FK_CTHD_HoaDon
        FOREIGN KEY(ma_hd)
        REFERENCES HoaDon(ma_hd),

    CONSTRAINT FK_CTHD_LichSan
        FOREIGN KEY(ma_lich)
        REFERENCES LichSan(ma_lich),

    CONSTRAINT FK_CTHD_DichVu
        FOREIGN KEY(ma_dv)
        REFERENCES DichVu(ma_dv)
);
--=================================================
-- DỮ LIỆU KHÁCH HÀNG
--=================================================

INSERT INTO KhachHang VALUES
('KH001',N'Nguyễn Văn An','0911111111','an@gmail.com'),
('KH002',N'Trần Thị Bình','0911111112','binh@gmail.com'),
('KH003',N'Lê Văn Cường','0911111113','cuong@gmail.com'),
('KH004',N'Phạm Minh Đức','0911111114','duc@gmail.com'),
('KH005',N'Hoàng Hải','0911111115','hai@gmail.com'),
('KH006',N'Nguyễn Văn Hùng','0911111116','hung@gmail.com'),
('KH007',N'Đỗ Quốc Khánh','0911111117','khanh@gmail.com'),
('KH008',N'Phạm Thị Lan','0911111118','lan@gmail.com'),
('KH009',N'Bùi Văn Long','0911111119','long@gmail.com'),
('KH010',N'Nguyễn Thị Mai','0911111120','mai@gmail.com');

--=================================================
-- DỮ LIỆU NHÂN VIÊN
--=================================================

INSERT INTO NhanVien VALUES
('NV001',N'Nguyễn Văn Nam','0981111111',N'Quản lý'),
('NV002',N'Trần Văn Minh','0981111112',N'Nhân viên'),
('NV003',N'Phạm Văn Quân','0981111113',N'Nhân viên'),
('NV004',N'Đỗ Văn Hòa','0981111114',N'Thu ngân'),
('NV005',N'Lê Thị Thu','0981111115',N'Nhân viên');

--=================================================
-- DỮ LIỆU SÂN
--=================================================

INSERT INTO San VALUES
('S01',N'Sân 1',N'Sân 5',300000,N'Trống'),
('S02',N'Sân 2',N'Sân 5',300000,N'Trống'),
('S03',N'Sân 3',N'Sân 7',450000,N'Đã đặt'),
('S04',N'Sân 4',N'Sân 7',450000,N'Trống'),
('S05',N'Sân 5',N'Sân 11',700000,N'Bảo trì'),
('S06',N'Sân 6',N'Sân 11',700000,N'Trống');

--=================================================
-- DỮ LIỆU DỊCH VỤ
--=================================================

INSERT INTO DichVu VALUES
('DV01',N'Nước suối',10000),
('DV02',N'Khăn lạnh',5000),
('DV03',N'Nước ngọt',15000),
('DV04',N'Bia',25000),
('DV05',N'Mì ly',30000),
('DV06',N'Xúc xích',20000),
('DV07',N'Áo bib',50000),
('DV08',N'Thuê bóng',100000),
('DV09',N'Giày đá bóng',150000),
('DV10',N'Găng tay thủ môn',80000);

--=================================================
-- DỮ LIỆU LỊCH SÂN
--=================================================

INSERT INTO LichSan VALUES
('L001','S01',N'Sáng','2026-07-01 07:00','2026-07-01 08:30',N'Đã đặt'),
('L002','S01',N'Sáng','2026-07-01 09:00','2026-07-01 10:30',N'Trống'),
('L003','S02',N'Sáng','2026-07-01 07:00','2026-07-01 08:30',N'Đã đặt'),
('L004','S02',N'Chiều','2026-07-01 15:00','2026-07-01 16:30',N'Trống'),
('L005','S03',N'Tối','2026-07-01 18:00','2026-07-01 19:30',N'Đã đặt'),
('L006','S03',N'Tối','2026-07-01 20:00','2026-07-01 21:30',N'Trống'),
('L007','S04',N'Sáng','2026-07-02 07:00','2026-07-02 08:30',N'Đã đặt'),
('L008','S05',N'Chiều','2026-07-02 15:00','2026-07-02 16:30',N'Bảo trì'),
('L009','S06',N'Tối','2026-07-02 18:00','2026-07-02 19:30',N'Trống'),
('L010','S06',N'Tối','2026-07-02 20:00','2026-07-02 21:30',N'Đã đặt');

--=================================================
-- DỮ LIỆU HÓA ĐƠN
--=================================================

INSERT INTO HoaDon VALUES
('HD001','KH001','NV001','2026-07-01',460000,N'Đã thanh toán'),
('HD002','KH002','NV002','2026-07-01',320000,N'Đã thanh toán'),
('HD003','KH003','NV003','2026-07-01',740000,N'Đã thanh toán'),
('HD004','KH004','NV004','2026-07-02',470000,N'Chưa thanh toán'),
('HD005','KH005','NV005','2026-07-02',350000,N'Đã thanh toán'),
('HD006','KH006','NV001','2026-07-02',710000,N'Đã thanh toán'),
('HD007','KH007','NV002','2026-07-03',470000,N'Đã thanh toán'),
('HD008','KH008','NV003','2026-07-03',330000,N'Đã thanh toán'),
('HD009','KH009','NV004','2026-07-03',800000,N'Chưa thanh toán'),
('HD010','KH010','NV005','2026-07-03',500000,N'Đã thanh toán');

--=================================================
-- DỮ LIỆU CHI TIẾT HÓA ĐƠN
--=================================================

INSERT INTO CTHD(ma_hd,ma_lich,ma_dv,so_luong,don_gia,thanh_tien)
VALUES
('HD001','L001','DV01',2,10000,20000),
('HD001','L001','DV08',1,100000,100000),

('HD002','L003','DV02',4,5000,20000),
('HD002','L003','DV03',6,15000,90000),

('HD003','L005','DV04',10,25000,250000),
('HD003','L005','DV05',3,30000,90000),

('HD004','L007','DV06',5,20000,100000),
('HD004','L007','DV01',6,10000,60000),

('HD005','L010','DV07',2,50000,100000),
('HD005','L010','DV03',4,15000,60000),

('HD006','L001','DV09',2,150000,300000),
('HD006','L001','DV10',1,80000,80000),

('HD007','L003','DV05',5,30000,150000),
('HD007','L003','DV01',8,10000,80000),

('HD008','L005','DV02',10,5000,50000),
('HD008','L005','DV04',8,25000,200000),

('HD009','L007','DV08',1,100000,100000),
('HD009','L007','DV03',6,15000,90000),

('HD010','L010','DV06',5,20000,100000),
('HD010','L010','DV01',5,10000,50000);

--=================================================
-- KIỂM TRA DỮ LIỆU
--=================================================

SELECT * FROM KhachHang;
SELECT * FROM NhanVien;
SELECT * FROM San;
SELECT * FROM DichVu;
SELECT * FROM LichSan;
SELECT * FROM HoaDon;
SELECT * FROM CTHD;
