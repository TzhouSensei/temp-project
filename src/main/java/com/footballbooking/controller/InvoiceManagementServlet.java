package com.footballbooking.controller;

import com.footballbooking.config.DBConnection;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.*;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/admin/invoice-management")
public class InvoiceManagementServlet extends HttpServlet {
    protected void doGet(HttpServletRequest q, HttpServletResponse p) throws ServletException, IOException {
        try (Connection c = DBConnection.getConnection()) {
            String search = q.getParameter("search");
            String status = q.getParameter("status");
            int page = Math.max(1, parseInt(q.getParameter("page"), 1));
            int size = 10;

            StringBuilder sql = new StringBuilder("SELECT ma_hd, ho_ten, sdt, ten_san, ngay_dat, buoi, ca, tong_tien, tien_coc, trang_thai FROM HoaDon hd JOIN KhachHang kh ON hd.ma_kh=kh.ma_kh WHERE 1=1");
            List<String> args = new ArrayList<>();
            if (search != null && !search.isEmpty()) { sql.append(" AND (ma_hd LIKE ? OR ho_ten LIKE ?)"); args.add("%"+search+"%"); args.add("%"+search+"%"); }
            if (status != null && !status.isEmpty()) { sql.append(" AND trang_thai = ?"); args.add(status); }

            List<Map<String, Object>> rows = new ArrayList<>();
            try (PreparedStatement ps = c.prepareStatement(sql.toString())) {
                bind(ps, args);
                ResultSet rs = ps.executeQuery();
                while (rs.next()) rows.add(mapRow(rs));
            }

            q.setAttribute("rows", rows);
            q.setAttribute("totalPages", 1);
            q.setAttribute("page", page);
            q.getRequestDispatcher("/jsp/admin/invoice-management.jsp").forward(q, p);
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }

    protected void doPost(HttpServletRequest q, HttpServletResponse p) throws ServletException, IOException {
        try (Connection c = DBConnection.getConnection()) {
            String op = q.getParameter("op");
            String id = q.getParameter("id");
            if ("cancel".equals(op)) {
                try (PreparedStatement ps = c.prepareStatement("UPDATE HoaDon SET trang_thai=N'ĐÃ HỦY' WHERE ma_hd=?")) {
                    ps.setString(1, id);
                    ps.executeUpdate();
                }
            }
            p.sendRedirect(q.getContextPath() + "/admin/invoice-management");
        } catch (Exception e) { throw new ServletException(e); }
    }

    private void bind(PreparedStatement ps, List<String> a) throws SQLException { for (int i = 0; i < a.size(); i++) ps.setString(i+1, a.get(i)); }
    private int parseInt(String s, int d) { try { return Integer.parseInt(s); } catch (Exception e) { return d; } }
    private Map<String, Object> mapRow(ResultSet rs) throws SQLException {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("ma_hd", rs.getString("ma_hd"));
        m.put("ho_ten", rs.getString("ho_ten"));
        m.put("sdt", rs.getString("sdt"));
        m.put("ten_san", rs.getString("ten_san"));
        m.put("ngay_dat", rs.getDate("ngay_dat"));
        m.put("buoi", rs.getString("buoi"));
        m.put("ca", rs.getString("ca"));
        m.put("tong_tien", rs.getBigDecimal("tong_tien"));
        m.put("tien_coc", rs.getBigDecimal("tien_coc"));
        m.put("trang_thai", rs.getString("trang_thai"));
        return m;
    }
}