package com.footballbooking.controller;

import com.footballbooking.config.DBConnection;
import jakarta.servlet.*;
import jakarta.servlet.annotation.*;
import jakarta.servlet.http.*;

import java.io.*;
import java.sql.*;
import java.util.*;

@WebServlet("/admin/manage")
public class AdminCrudServlet extends HttpServlet {
    private static final Map<String, String> L = new HashMap<>();
    static {
        L.put("San", "Sân"); L.put("LichSan", "Lịch Sân"); L.put("KhachHang", "Khách Hàng");
        L.put("NhanVien", "Nhân Viên"); L.put("DichVu", "Dịch Vụ"); L.put("HoaDon", "Hóa Đơn");
        L.put("CTHD", "Chi Tiết Hóa Đơn");
        L.put("ma_san", "Mã Sân"); L.put("ten_san", "Tên Sân"); L.put("loai_san", "Loại Sân");
        L.put("gia_theo_gio", "Giá/Giờ"); L.put("trang_thai", "Trạng Thái");
        L.put("ma_lich", "Mã Lịch"); L.put("ngay_dat", "Ngày Đặt"); L.put("buoi", "Buổi");
        L.put("so_ca", "Số Ca"); L.put("ca", "Ca"); L.put("gio_bat_dau", "Bắt Đầu");
        L.put("gio_ket_thuc", "Kết Thúc");
        L.put("ma_kh", "Mã KH"); L.put("ho_ten", "Họ Tên"); L.put("sdt", "Số Điện Thoại");
        L.put("email", "Email");
        L.put("ma_nv", "Mã NV"); L.put("ten_nv", "Tên NV"); L.put("chuc_vu", "Chức Vụ");
        L.put("ma_dv", "Mã DV"); L.put("ten_dv", "Tên DV"); L.put("don_gia", "Đơn Giá");
        L.put("ma_hd", "Mã HĐ"); L.put("ngay_lap", "Ngày Lập"); L.put("tong_tien", "Tổng Tiền");
        L.put("tien_coc", "Tiền Cọc"); L.put("so_tien_con_lai", "Còn Lại");
        L.put("han_thanh_toan", "Hạn Thanh Toán");
        L.put("ma_cthd", "Mã CTHD"); L.put("so_luong", "Số Lượng"); L.put("thanh_tien", "Thành Tiền");
    }

    public static final class Meta {
        final String table, pk;
        final String[] cols;
        Meta(String t, String p, String... c) {
            table = t; pk = p; cols = c;
        }
        public String getTable() { return table; }
        public String getPk() { return pk; }
        public String[] getCols() { return cols; }
    }

    private static final Map<String, Meta> M = new LinkedHashMap<>();
    static {
        M.put("San", new Meta("San", "ma_san", "ma_san", "ten_san", "loai_san", "gia_theo_gio", "trang_thai"));
        M.put("LichSan", new Meta("LichSan", "ma_lich", "ma_lich", "ma_san", "ngay_dat", "buoi", "so_ca", "ca", "gio_bat_dau", "gio_ket_thuc", "trang_thai"));
        M.put("KhachHang", new Meta("KhachHang", "ma_kh", "ma_kh", "ho_ten", "sdt", "email"));
        M.put("NhanVien", new Meta("NhanVien", "ma_nv", "ma_nv", "ten_nv", "sdt", "chuc_vu"));
        M.put("DichVu", new Meta("DichVu", "ma_dv", "ma_dv", "ten_dv", "don_gia"));
        M.put("HoaDon", new Meta("HoaDon", "ma_hd", "ma_hd", "ma_kh", "ma_nv", "ngay_lap", "tong_tien", "tien_coc", "so_tien_con_lai", "han_thanh_toan", "trang_thai"));
        M.put("CTHD", new Meta("CTHD", "ma_cthd", "ma_cthd", "ma_hd", "ma_lich", "ma_dv", "so_luong", "don_gia", "thanh_tien"));
    }

    private Meta meta(HttpServletRequest q) throws ServletException {
        Meta m = M.get(q.getParameter("entity"));
        if (m == null) throw new ServletException("Danh mục không hợp lệ");
        return m;
    }

    protected void doGet(HttpServletRequest q, HttpServletResponse p) throws ServletException, IOException {
        try {
            q.setAttribute("L", L);
            Meta m = meta(q);
            String a = q.getParameter("action");
            if ("form".equals(a)) {
                q.setAttribute("record", find(m, q.getParameter("id")));
                q.setAttribute("isNew", q.getParameter("id") == null);
                q.setAttribute("meta", m);
                q.getRequestDispatcher("/jsp/admin/form.jsp").forward(q, p);
                return;
            }
            list(q, p, m);
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }

    private void list(HttpServletRequest q, HttpServletResponse p, Meta m) throws Exception {
        String search = val(q, "search");
        String status = val(q, "status");
        String sort = val(q, "sort");
        if (!contains(m.cols, sort)) sort = m.pk;
        String dir = "desc".equalsIgnoreCase(q.getParameter("dir")) ? "DESC" : "ASC";

        int page = Math.max(1, num(q.getParameter("page"), 1));
        int size = 8;
        int off = (page - 1) * size;
        boolean hasStatus = contains(m.cols, "trang_thai");

        StringBuilder where = new StringBuilder(" WHERE 1=1");
        List<String> args = new ArrayList<>();

        if (!search.isEmpty()) {
            where.append(" AND (");
            for (int i = 0; i < m.cols.length; i++) {
                if (i > 0) where.append(" OR ");
                where.append("CAST(").append(m.cols[i]).append(" AS NVARCHAR(200)) LIKE ?");
                args.add("%" + search + "%");
            }
            where.append(")");
        }
        if (hasStatus && !status.isEmpty()) {
            where.append(" AND trang_thai=?");
            args.add(status);
        }

        String base = " FROM " + m.table + where;

        // Get total count
        int total = 0;
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement("SELECT COUNT(*)" + base)) {
            bind(s, args);
            ResultSet r = s.executeQuery();
            if (r.next()) total = r.getInt(1);
        }

        // Get rows
        List<Map<String, Object>> rows = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement(
                     "SELECT " + String.join(",", m.cols) + base + " ORDER BY " + sort + " " + dir + " OFFSET ? ROWS FETCH NEXT ? ROWS ONLY")) {
            bind(s, args);
            s.setInt(args.size() + 1, off);
            s.setInt(args.size() + 2, size);
            ResultSet r = s.executeQuery();
            while (r.next()) {
                Map<String, Object> x = new LinkedHashMap<>();
                for (String col : m.cols) x.put(col, r.getObject(col));
                rows.add(x);
            }
        }

        q.setAttribute("meta", m);
        q.setAttribute("rows", rows);
        q.setAttribute("totalPages", Math.max(1, (int) Math.ceil(total / (double) size)));
        q.setAttribute("page", page);
        q.setAttribute("hasStatus", hasStatus);
        q.getRequestDispatcher("/jsp/admin/list.jsp").forward(q, p);
    }

    protected void doPost(HttpServletRequest q, HttpServletResponse p) throws ServletException, IOException {
        try {
            Meta m = meta(q);
            String op = q.getParameter("op");
            String id = q.getParameter(m.pk);
            if ("delete".equals(op)) {
                try (Connection c = DBConnection.getConnection();
                     PreparedStatement s = c.prepareStatement("DELETE FROM " + m.table + " WHERE " + m.pk + "=?")) {
                    s.setString(1, id);
                    s.executeUpdate();
                }
            } else {
                save(q, m, "create".equals(op));
            }
            p.sendRedirect(q.getContextPath() + "/admin/manage?entity=" + m.table + "&ok=1");
        } catch (Exception e) {
            q.setAttribute("error", friendly(e));
            doGet(q, p);
        }
    }

    private void save(HttpServletRequest q, Meta m, boolean create) throws SQLException {
        List<String> cols = new ArrayList<>(Arrays.asList(m.cols));
        if (!create || "CTHD".equals(m.table)) cols.remove(m.pk);

        StringBuilder sql = new StringBuilder(create ? "INSERT INTO " + m.table + " (" : "UPDATE " + m.table + " SET ");
        if (create) sql.append(String.join(",", cols)).append(") VALUES (");
        for (int i = 0; i < cols.size(); i++) {
            if (i > 0) sql.append(',');
            sql.append(create ? "?" : cols.get(i) + "=?");
        }
        sql.append(create ? ")" : " WHERE " + m.pk + "=?");

        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement(sql.toString())) {
            int i = 1;
            for (String col : cols) {
                String v = q.getParameter(col);
                if (v == null || v.trim().isEmpty()) s.setNull(i++, Types.VARCHAR);
                else s.setString(i++, v.trim());
            }
            if (!create) s.setString(i, q.getParameter(m.pk));
            s.executeUpdate();
        }
    }

    private Map<String, Object> find(Meta m, String id) throws SQLException {
        if (id == null) return null;
        try (Connection c = DBConnection.getConnection();
             PreparedStatement s = c.prepareStatement(
                     "SELECT " + String.join(",", m.cols) + " FROM " + m.table + " WHERE " + m.pk + "=?")) {
            s.setString(1, id);
            ResultSet r = s.executeQuery();
            if (!r.next()) return null;
            Map<String, Object> x = new LinkedHashMap<>();
            for (String col : m.cols) x.put(col, r.getObject(col));
            return x;
        }
    }

    private static void bind(PreparedStatement s, List<String> a) throws SQLException {
        for (int i = 0; i < a.size(); i++) s.setString(i + 1, a.get(i));
    }

    private static String val(HttpServletRequest q, String k) {
        String v = q.getParameter(k);
        return v == null ? "" : v.trim();
    }

    private static int num(String v, int d) {
        try { return Integer.parseInt(v); }
        catch (Exception e) { return d; }
    }

    private static boolean contains(String[] a, String x) {
        for (String v : a) if (v.equals(x)) return true;
        return false;
    }

    private static String friendly(Exception e) {
        return "Không thể lưu dữ liệu. Kiểm tra mã trùng hoặc khóa liên kết.";
    }
}