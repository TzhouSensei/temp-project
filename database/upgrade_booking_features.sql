/* Run once AFTER DB QuanLySanBong.sql. This retains existing sample data. */
USE QuanLySanBong;
GO
IF COL_LENGTH('LichSan','ngay_dat') IS NULL ALTER TABLE LichSan ADD ngay_dat DATE NULL;
IF COL_LENGTH('LichSan','buoi') IS NULL ALTER TABLE LichSan ADD buoi NVARCHAR(20) NULL;
IF COL_LENGTH('LichSan','so_ca') IS NULL ALTER TABLE LichSan ADD so_ca TINYINT NULL;
UPDATE LichSan SET ngay_dat=CAST(gio_bat_dau AS DATE),buoi=ca WHERE ngay_dat IS NULL;
UPDATE LichSan SET trang_thai=N'CÒN TRỐNG' WHERE trang_thai=N'Trống';
UPDATE LichSan SET trang_thai=N'ĐÃ ĐẶT' WHERE trang_thai=N'Đã đặt';
UPDATE HoaDon SET trang_thai=N'ĐÃ THANH TOÁN' WHERE trang_thai=N'Đã thanh toán';
UPDATE HoaDon SET trang_thai=N'CHƯA THANH TOÁN' WHERE trang_thai=N'Chưa thanh toán';
IF COL_LENGTH('HoaDon','tien_coc') IS NULL ALTER TABLE HoaDon ADD tien_coc DECIMAL(18,2) NOT NULL CONSTRAINT DF_HoaDon_coc DEFAULT 200000;
IF COL_LENGTH('HoaDon','so_tien_con_lai') IS NULL ALTER TABLE HoaDon ADD so_tien_con_lai DECIMAL(18,2) NOT NULL CONSTRAINT DF_HoaDon_conlai DEFAULT 0;
IF COL_LENGTH('HoaDon','han_thanh_toan') IS NULL ALTER TABLE HoaDon ADD han_thanh_toan DATETIME NULL;
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='UX_LichSan_SanNgayCa') CREATE UNIQUE INDEX UX_LichSan_SanNgayCa ON LichSan(ma_san,ngay_dat,so_ca) WHERE so_ca IS NOT NULL;
GO
