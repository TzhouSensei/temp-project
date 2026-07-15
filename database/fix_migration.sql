-- Chạy trong SSMS nếu gặp lỗi database (thiếu cột, đặt sân không được)
USE QuanLySanBong;
GO

IF COL_LENGTH('LichSan', 'buoi') IS NULL ALTER TABLE LichSan ADD buoi NVARCHAR(20) NULL;
IF COL_LENGTH('LichSan', 'ngay_dat') IS NULL ALTER TABLE LichSan ADD ngay_dat DATE NULL;
IF COL_LENGTH('LichSan', 'so_ca') IS NULL ALTER TABLE LichSan ADD so_ca TINYINT NULL;
IF COL_LENGTH('HoaDon', 'han_thanh_toan') IS NULL ALTER TABLE HoaDon ADD han_thanh_toan DATETIME NULL;
IF COL_LENGTH('HoaDon', 'tien_coc') IS NULL ALTER TABLE HoaDon ADD tien_coc DECIMAL(18,2) NOT NULL DEFAULT 200000;
IF COL_LENGTH('HoaDon', 'so_tien_con_lai') IS NULL ALTER TABLE HoaDon ADD so_tien_con_lai DECIMAL(18,2) NOT NULL DEFAULT 0;
IF COL_LENGTH('NhanVien', 'mat_khau') IS NULL ALTER TABLE NhanVien ADD mat_khau NVARCHAR(100) NULL;
GO

UPDATE LichSan SET ngay_dat = CAST(gio_bat_dau AS DATE) WHERE ngay_dat IS NULL AND gio_bat_dau IS NOT NULL;
UPDATE LichSan SET buoi = ca WHERE buoi IS NULL AND ca IS NOT NULL;
UPDATE NhanVien SET mat_khau = N'admin123' WHERE mat_khau IS NULL;
GO

PRINT N'Migration hoàn tất.';
GO
