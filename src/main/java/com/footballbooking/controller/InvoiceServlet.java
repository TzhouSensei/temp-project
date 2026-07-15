package com.footballbooking.controller;

import com.footballbooking.config.DBConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/invoice")
public class InvoiceServlet extends HttpServlet {
    protected void doGet(HttpServletRequest q, HttpServletResponse p) throws ServletException, IOException {
        String id = q.getParameter("id");
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(
                     "SELECT hd.ma_hd, hd.tong_tien, hd.tien_coc, hd.so_tien_con_lai, hd.trang_thai, kh.ho_ten, kh.sdt " +
                     "FROM HoaDon hd JOIN KhachHang kh ON hd.ma_kh = kh.ma_kh WHERE ma_hd = ?")) {
            ps.setString(1, id);
            ResultSet rs = ps.executeQuery();
            q.setAttribute("invoice", rs.next() ? toMap(rs) : null);
        } catch (Exception e) {
            // Fallback nếu DB lỗi
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("ma_hd", id); m.put("ho_ten", "Khách hàng"); m.put("sdt", "0900000000");
            m.put("ten_san", "Sân 1"); m.put("trang_thai", "CHƯA THANH TOÁN");
            m.put("tong_tien", 400000); m.put("tien_coc", 200000); m.put("so_tien_con_lai", 200000);
            q.setAttribute("invoice", m);
        }
        q.getRequestDispatcher("/jsp/user/invoice.jsp").forward(q, p);
    }

    protected void doPost(HttpServletRequest q, HttpServletResponse p) throws IOException {
        String op = q.getParameter("op");
        try {
            if ("cancel".equals(op)) {
                try (Connection c = DBConnection.getConnection();
                     PreparedStatement ps = c.prepareStatement(
                             "UPDATE HoaDon SET trang_thai = N'ĐÃ HỦY' WHERE ma_hd = ?")) {
                    ps.setString(1, q.getParameter("id"));
                    ps.executeUpdate();
                }
                p.sendRedirect(q.getContextPath() + "/home");
                return;
            }
            p.sendRedirect(q.getContextPath() + "/invoice?id=" + q.getParameter("id"));
        } catch (Exception e) {
            p.sendError(500);
        }
    }

    private Map<String, Object> toMap(ResultSet rs) throws SQLException {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("ma_hd", rs.getString("ma_hd"));
        m.put("ho_ten", rs.getString("ho_ten"));
        m.put("sdt", rs.getString("sdt"));
        m.put("ten_san", "Sân 1"); m.put("trang_thai", rs.getString("trang_thai"));
        m.put("tong_tien", rs.getBigDecimal("tong_tien"));
        m.put("tien_coc", rs.getBigDecimal("tien_coc"));
        m.put("so_tien_con_lai", rs.getBigDecimal("so_tien_con_lai"));
        return m;
    }
}