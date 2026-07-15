/* Tạo lịch sân mẫu cho 7 ngày tới - chạy sau football_booking.sql */
USE QuanLySanBong;
GO

DECLARE @ngay DATE = CAST(GETDATE() AS DATE);
DECLARE @i INT = 0;

WHILE @i < 7
BEGIN
    DECLARE @ngay_dat DATE = DATEADD(DAY, @i, @ngay);
    
    -- Duyệt qua tất cả sân
    DECLARE @sancur CURSOR;
    DECLARE @ma_san VARCHAR(10);
    DECLARE @stt INT = 1;
    
    SET @sancur = CURSOR FOR SELECT ma_san FROM San;
    OPEN @sancur;
    FETCH NEXT FROM @sancur INTO @ma_san;
    
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @stt = 1;
        -- Ca 1-9 cho mỗi sân
        WHILE @stt <= 9
        BEGIN
            DECLARE @ma_lich VARCHAR(20) = 'L' + RIGHT('0' + CAST(@i AS VARCHAR), 1) + LEFT(@ma_san, 2) + 'C' + CAST(@stt AS VARCHAR);
            DECLARE @buoi NVARCHAR(20) = CASE WHEN @stt <= 3 THEN N'Sáng' WHEN @stt <= 6 THEN N'Chiều' ELSE N'Tối' END;
            DECLARE @ca NVARCHAR(30) = N'Ca ' + CAST(@stt AS VARCHAR);
            DECLARE @start_hour INT = CASE @stt 
                WHEN 1 THEN 6 WHEN 2 THEN 8 WHEN 3 THEN 10 
                WHEN 4 THEN 13 WHEN 5 THEN 15 WHEN 6 THEN 17 
                WHEN 7 THEN 19 WHEN 8 THEN 21 WHEN 9 THEN 23 END;
            DECLARE @end_hour INT = @start_hour + 2;
            
            INSERT INTO LichSan (ma_lich, ma_san, ngay_dat, buoi, ca, so_ca, gio_bat_dau, gio_ket_thuc, trang_thai)
            VALUES (@ma_lich, @ma_san, @ngay_dat, @buoi, @ca, @stt, 
                DATEADD(HOUR, @start_hour, @ngay_dat), 
                DATEADD(HOUR, @end_hour, @ngay_dat), 
                N'CÒN TRỐNG');
            
            SET @stt = @stt + 1;
        END
        
        FETCH NEXT FROM @sancur INTO @ma_san;
    END
    
    CLOSE @sancur;
    DEALLOCATE @sancur;
    
    SET @i = @i + 1;
END

PRINT N'Đã tạo lịch sân mẫu cho tất cả sân.';
GO