package com.footballbooking.repository;

import com.footballbooking.config.DBConnection;
import com.footballbooking.utils.Slots;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * DAO — truy vấn và ghi dữ liệu đặt sân (schema QuanLySanBong).
 */
public class BookingRepository {

    private static final String FREE = "C\u00d2N TR\u1ed0NG";
    private static final String HOLD = "\u0110ANG GI\u1eee CH\u1ed6";
    private static final String BOOKED = "\u0110\u00c3 \u0110\u1eb6T";
    private static final String UNPAID = "CH\u01afA THANH TO\u00c1N";
    private static final String PROCESSING = "\u0110ANG X\u1ef0 L\u00dd";
    private static final String PAID = "\u0110\u00c3 THANH TO\u00c1N";
    private static final String CANCEL = "\u0110\u00c3 H\u1ee6Y";
    private static final String EVENT = "S\u1ef0 KI\u1ec6N";

    static {
        try (Connection c = DBConnection.getConnection(); Statement s = c.createStatement()) {
            s.execute("IF COL_LENGTH('HoaDon','han_thanh_toan') IS NULL ALTER TABLE HoaDon ADD han_thanh_toan DATETIME NULL");
            s.execute("IF COL_LENGTH('HoaDon','tien_coc') IS NULL ALTER TABLE HoaDon ADD tien_coc DECIMAL(18,2) NOT NULL DEFAULT 200000");
            s.execute("IF COL_LENGTH('HoaDon','so_tien_con_lai') IS NULL ALTER TABLE HoaDon ADD so_tien_con_lai DECIMAL(18,2) NOT NULL DEFAULT 0");
            s.execute("IF COL_LENGTH('LichSan','so_ca') IS NULL ALTER TABLE LichSan ADD so_ca TINYINT NULL");
            s.execute("IF COL_LENGTH('LichSan','ngay_dat') IS NULL ALTER TABLE LichSan ADD ngay_dat DATE NULL");
            s.execute("IF COL_LENGTH('LichSan','buoi') IS NULL ALTER TABLE LichSan ADD buoi NVARCHAR(20) NULL");
            s.execute("IF COL_LENGTH('NhanVien','mat_khau') IS NULL ALTER TABLE NhanVien ADD mat_khau NVARCHAR(100) NULL");
            
            // Repair data
            s.execute("UPDATE NhanVien SET mat_khau=N'admin123' WHERE mat_khau IS NULL OR mat_khau=''");
            s.execute("IF NOT EXISTS (SELECT 1 FROM NhanVien WHERE ma_nv='NV001' OR sdt='0900000000') " +
                      "INSERT INTO NhanVien (ma_nv, ten_nv, sdt, chuc_vu, mat_khau) VALUES ('NV001', N'Quản trị viên', '0900000000', N'Admin', N'admin123')");
            
            // Update pricing (300,000 VND / hour -> 600,000 / 2 hours)
            s.execute("UPDATE San SET gia_theo_gio=300000");
            
            s.execute("UPDATE LichSan SET ngay_dat=CAST(gio_bat_dau AS DATE) WHERE ngay_dat IS NULL AND gio_bat_dau IS NOT NULL");
            s.execute("UPDATE LichSan SET buoi=ca WHERE buoi IS NULL AND ca IS NOT NULL");
        } catch (Exception e) {
            System.err.println("Schema migration: " + e.getMessage());
        }
    }

    public List<Map<String, Object>> fields() throws SQLException {
        return query("SELECT ma_san,ten_san,loai_san,gia_theo_gio,trang_thai FROM San WHERE trang_thai<>N'B\u1ea2O TR\u00cc' "
                + "ORDER BY CASE ma_san WHEN 'S01' THEN 1 WHEN 'S02' THEN 2 WHEN 'SVIP' THEN 3 "
                + "WHEN 'S04' THEN 4 WHEN 'S05' THEN 5 WHEN 'S06' THEN 6 WHEN 'S07' THEN 7 WHEN 'S08' THEN 8 ELSE 99 END");
    }

    /** Lấy 9 ca cố định kèm trạng thái thực tế từ LichSan. */
    public List<Map<String, Object>> slots(String san, LocalDate d) throws SQLException {
        StringBuilder values = new StringBuilder();
        for (String[] x : Slots.DATA) {
            if (values.length() > 0) values.append(',');
            values.append('(').append(x[1]).append(",N'").append(x[0]).append("','")
                    .append(x[2]).append("','").append(x[3]).append("','").append(x[4]).append("')");
        }
        String sql = "SELECT x.so_ca,x.buoi,x.gio_bat_dau,x.gio_ket_thuc,x.nhan_ca,"
                + "ISNULL(l.trang_thai,N'" + FREE + "') trang_thai,"
                + "CASE WHEN l.trang_thai=N'" + HOLD + "' THEN 1"
                + " WHEN l.trang_thai=N'" + BOOKED + "' THEN 2"
                + " WHEN l.trang_thai=N'" + EVENT + "' THEN 4 ELSE 0 END status_code "
                + "FROM (VALUES " + values + ") x(so_ca,buoi,gio_bat_dau,gio_ket_thuc,nhan_ca) "
                + "LEFT JOIN LichSan l ON l.ma_san=? AND l.ngay_dat=? AND l.so_ca=x.so_ca "
                + "ORDER BY x.so_ca";
        try (Connection c = DBConnection.getConnection(); PreparedStatement p = c.prepareStatement(sql)) {
            p.setString(1, san);
            p.setDate(2, Date.valueOf(d));
            return rows(p.executeQuery());
        }
    }

    /** Tạo khách hàng (nếu mới), lịch giữ chỗ, hóa đơn và chi tiết — trong một transaction. */
    public String createBooking(String san, LocalDate day, int ca, String name, String phone) throws Exception {
        if (!Slots.valid(ca)) throw new IllegalArgumentException("Ca không hợp lệ");
        if (!isSlotFree(san, day, ca)) throw new IllegalStateException("Ca này đã được đặt hoặc đang giữ chỗ");

        String[] sl = Slots.get(ca);
        try (Connection c = DBConnection.getConnection()) {
            c.setAutoCommit(false);
            try {
                String kh = customer(c, name, phone);
                String lich = next(c, "LichSan", "ma_lich", "L", 3);

                LocalTime start = LocalTime.parse(sl[2]);
                LocalTime end = LocalTime.parse(sl[3]);
                LocalDateTime startDt = day.atTime(start);
                LocalDateTime endDt = day.atTime(end);
                if (!end.isAfter(start)) endDt = endDt.plusDays(1); // Ca 9: 23:00 → 01:00

                try (PreparedStatement p = c.prepareStatement(
                        "INSERT INTO LichSan(ma_lich,ma_san,ca,gio_bat_dau,gio_ket_thuc,trang_thai,ngay_dat,buoi,so_ca) VALUES(?,?,?,?,?,?,?,?,?)")) {
                    p.setString(1, lich);
                    p.setString(2, san);
                    p.setString(3, sl[2] + " - " + sl[3]);
                    p.setTimestamp(4, Timestamp.valueOf(startDt));
                    p.setTimestamp(5, Timestamp.valueOf(endDt));
                    p.setString(6, HOLD);
                    p.setDate(7, Date.valueOf(day));
                    p.setString(8, sl[0]);
                    p.setInt(9, ca);
                    p.executeUpdate();
                }

                String hd = next(c, "HoaDon", "ma_hd", "HD", 6);
                try (PreparedStatement p = c.prepareStatement(
                        "INSERT INTO HoaDon(ma_hd,ma_kh,ma_nv,ngay_lap,tong_tien,tien_coc,so_tien_con_lai,han_thanh_toan,trang_thai) "
                                + "SELECT ?,?,(SELECT TOP 1 ma_nv FROM NhanVien),SYSDATETIME(),gia_theo_gio*2,200000,gia_theo_gio*2-200000,DATEADD(MINUTE,60,SYSDATETIME()),? FROM San WHERE ma_san=?")) {
                    p.setString(1, hd);
                    p.setString(2, kh);
                    p.setString(3, UNPAID);
                    p.setString(4, san);
                    p.executeUpdate();
                }

                try (PreparedStatement p = c.prepareStatement(
                        "INSERT INTO CTHD(ma_hd,ma_lich,ma_dv,so_luong,don_gia,thanh_tien) SELECT ?,?,NULL,1,gia_theo_gio*2,gia_theo_gio*2 FROM San WHERE ma_san=?")) {
                    p.setString(1, hd);
                    p.setString(2, lich);
                    p.setString(3, san);
                    p.executeUpdate();
                }

                c.commit();
                return hd;
            } catch (Exception e) {
                c.rollback();
                throw e;
            } finally {
                c.setAutoCommit(true);
            }
        }
    }

    private boolean isSlotFree(String san, LocalDate day, int ca) throws SQLException {
        String sql = "SELECT trang_thai FROM LichSan WHERE ma_san=? AND ngay_dat=? AND so_ca=?";
        try (Connection c = DBConnection.getConnection(); PreparedStatement p = c.prepareStatement(sql)) {
            p.setString(1, san);
            p.setDate(2, Date.valueOf(day));
            p.setInt(3, ca);
            ResultSet r = p.executeQuery();
            if (!r.next()) return true;
            String st = r.getString(1);
            return FREE.equals(st) || CANCEL.equals(st);
        }
    }

    private String customer(Connection c, String name, String phone) throws SQLException {
        try (PreparedStatement p = c.prepareStatement("SELECT ma_kh FROM KhachHang WHERE sdt=?")) {
            p.setString(1, phone);
            ResultSet r = p.executeQuery();
            if (r.next()) return r.getString(1);
        }
        String id = next(c, "KhachHang", "ma_kh", "KH", 3);
        try (PreparedStatement p = c.prepareStatement("INSERT INTO KhachHang(ma_kh,ho_ten,sdt) VALUES(?,?,?)")) {
            p.setString(1, id);
            p.setString(2, name);
            p.setString(3, phone);
            p.executeUpdate();
        }
        return id;
    }

    private String next(Connection c, String table, String col, String prefix, int len) throws SQLException {
        try (Statement s = c.createStatement();
             ResultSet r = s.executeQuery("SELECT ISNULL(MAX(TRY_CONVERT(INT,SUBSTRING(" + col + "," + (prefix.length() + 1) + ",20))),0)+1 FROM " + table)) {
            r.next();
            return prefix + String.format("%0" + len + "d", r.getInt(1));
        }
    }

    public Map<String, Object> invoice(String id) throws SQLException {
        String sql = "SELECT h.*,k.ho_ten,k.sdt,s.ten_san,s.loai_san,l.ngay_dat,l.buoi,l.ca,l.so_ca,"
                + "CONVERT(VARCHAR(5),l.gio_bat_dau,108) gio_bat_dau,CONVERT(VARCHAR(5),l.gio_ket_thuc,108) gio_ket_thuc "
                + "FROM HoaDon h JOIN KhachHang k ON k.ma_kh=h.ma_kh "
                + "JOIN CTHD d ON d.ma_hd=h.ma_hd JOIN LichSan l ON l.ma_lich=d.ma_lich "
                + "JOIN San s ON s.ma_san=l.ma_san WHERE h.ma_hd=?";
        try (Connection c = DBConnection.getConnection(); PreparedStatement p = c.prepareStatement(sql)) {
            p.setString(1, id);
            List<Map<String, Object>> list = rows(p.executeQuery());
            return list.isEmpty() ? null : list.get(0);
        }
    }

    public boolean pay(String id) throws SQLException {
        try (Connection c = DBConnection.getConnection()) {
            c.setAutoCommit(false);
            try (PreparedStatement p = c.prepareStatement(
                    "UPDATE HoaDon SET trang_thai=? WHERE ma_hd=? AND trang_thai=? AND han_thanh_toan>SYSDATETIME()")) {
                p.setString(1, PAID);
                p.setString(2, id);
                p.setString(3, UNPAID);
                if (p.executeUpdate() != 1) {
                    c.rollback();
                    return false;
                }
            }
            try (PreparedStatement p = c.prepareStatement(
                    "UPDATE l SET trang_thai=? FROM LichSan l JOIN CTHD d ON d.ma_lich=l.ma_lich WHERE d.ma_hd=?")) {
                p.setString(1, BOOKED);
                p.setString(2, id);
                p.executeUpdate();
            }
            c.commit();
            return true;
        }
    }

    public boolean setProcessing(String id) throws SQLException {
        try (Connection c = DBConnection.getConnection()) {
            try (PreparedStatement p = c.prepareStatement(
                    "UPDATE HoaDon SET trang_thai=? WHERE ma_hd=? AND trang_thai=?")) {
                p.setString(1, PROCESSING);
                p.setString(2, id);
                p.setString(3, UNPAID);
                return p.executeUpdate() > 0;
            }
        }
    }

    public void expire() throws SQLException {
        try (Connection c = DBConnection.getConnection(); Statement s = c.createStatement()) {
            s.execute("UPDATE h SET trang_thai=N'" + CANCEL + "' FROM HoaDon h WHERE h.trang_thai=N'" + UNPAID + "' AND h.han_thanh_toan<SYSDATETIME()");
            s.execute("UPDATE l SET trang_thai=N'" + FREE + "' FROM LichSan l JOIN CTHD d ON d.ma_lich=l.ma_lich JOIN HoaDon h ON h.ma_hd=d.ma_hd WHERE h.trang_thai=N'" + CANCEL + "'");
        }
    }

    private List<Map<String, Object>> query(String sql) throws SQLException {
        try (Connection c = DBConnection.getConnection(); Statement s = c.createStatement()) {
            return rows(s.executeQuery(sql));
        }
    }

    private List<Map<String, Object>> rows(ResultSet rs) throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        ResultSetMetaData meta = rs.getMetaData();
        int cols = meta.getColumnCount();
        while (rs.next()) {
            Map<String, Object> row = new LinkedHashMap<>();
            for (int i = 1; i <= cols; i++) {
                row.put(meta.getColumnLabel(i), rs.getObject(i));
            }
            list.add(row);
        }
        return list;
    }
}