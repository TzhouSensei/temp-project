/* Migration - thêm cột thiếu cho database của bạn */
USE QuanLySanBong;
GO

-- Thêm cột cho NhanVien
IF COL_LENGTH('NhanVien', 'mat_khau') IS NULL
    ALTER TABLE NhanVien ADD mat_khau NVARCHAR(100) DEFAULT N'123456';

-- Thêm cột cho LichSan  
IF COL_LENGTH('LichSan', 'ngay_dat') IS NULL
    ALTER TABLE LichSan ADD ngay_dat DATE;
IF COL_LENGTH('LichSan', 'buoi') IS NULL
    ALTER TABLE LichSan ADD buoi NVARCHAR(20);
IF COL_LENGTH('LichSan', 'so_ca') IS NULL
    ALTER TABLE LichSan ADD so_ca TINYINT;

-- Thêm cột cho HoaDon
IF COL_LENGTH('HoaDon', 'tien_coc') IS NULL
    ALTER TABLE HoaDon ADD tien_coc DECIMAL(18,2) DEFAULT 200000;
IF COL_LENGTH('HoaDon', 'so_tien_con_lai') IS NULL
    ALTER TABLE HoaDon ADD so_tien_con_lai DECIMAL(18,2);
IF COL_LENGTH('HoaDon', 'han_thanh_toan') IS NULL
    ALTER TABLE HoaDon ADD han_thanh_toan DATETIME;

-- Cập nhật ngày đặt từ gio_bat_dau
UPDATE LichSan SET ngay_dat = CAST(gio_bat_dau AS DATE) WHERE ngay_dat IS NULL;

-- Cập nhật buổi
UPDATE LichSan SET buoi = N'Sáng' WHERE HOUR(gio_bat_dau) < 12;
UPDATE LichSan SET buoi = N'Chiều' WHERE HOUR(gio_bat_dau) >= 12 AND HOUR(gio_bat_dau) < 18;
UPDATE LichSan SET buoi = N'Tối' WHERE HOUR(gio_bat_dau) >= 18;

-- Thêm số ca dựa vào giờ
UPDATE LichSan SET so_ca = 1 WHERE HOUR(gio_bat_dau) = 6;
UPDATE LichSan SET so_ca = 2 WHERE HOUR(gio_bat_dau) = 8;
UPDATE LichSan SET so_ca = 3 WHERE HOUR(gio_bat_dau) = 10;
UPDATE LichSan SET so_ca = 4 WHERE HOUR(gio_bat_dau) = 12;
UPDATE LichSan SET so_ca = 5 WHERE HOUR(gio_bat_dau) = 14;
UPDATE LichSan SET so_ca = 6 WHERE HOUR(gio_bat_dau) = 16;
UPDATE LichSan SET so_ca = 7 WHERE HOUR(gio_bat_dau) = 18;
UPDATE LichSan SET so_ca = 8 WHERE HOUR(gio_bat_dau) = 20;
UPDATE LichSan SET so_ca = 9 WHERE HOUR(gio_bat_dau) = 22;

-- Thêm tài khoản admin mặc định
IF NOT EXISTS (SELECT 1 FROM NhanVien WHERE sdt = '0365365113')
    INSERT INTO NhanVien (ma_nv, ten_nv, sdt, chuc_vu, mat_khau) 
    VALUES ('NV002', N'Quản trị viên', '0365365113', N'Admin', '1');

GO
PRINT N'Migration hoàn thành.';