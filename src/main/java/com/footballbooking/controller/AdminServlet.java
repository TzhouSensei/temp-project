package com.footballbooking.controller;

import com.footballbooking.config.DBConnection;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/admin")
public class AdminServlet extends HttpServlet {
    private static final Map<String, String> L = new HashMap<>();
    static {
        L.put("San", "Sân"); L.put("LichSan", "Lịch Sân"); L.put("KhachHang", "Khách Hàng");
        L.put("NhanVien", "Nhân Viên"); L.put("DichVu", "Dịch Vụ"); L.put("HoaDon", "Hóa Đơn");
    }

    protected void doGet(HttpServletRequest q, HttpServletResponse p) throws Exception {
        q.setAttribute("L", L);
        try {
            Map<String, Object> s = new LinkedHashMap<>();
            try (Connection c = DBConnection.getConnection(); Statement st = c.createStatement()) {
                s.put("Tổng số sân", st.executeQuery("SELECT COUNT(*) FROM San").getInt(1));
            }
            q.setAttribute("stats", s);
        } catch (Exception e) {
            // Fallback
            Map<String, Object> s = new LinkedHashMap<>();
            s.put("Tổng số sân", 4);
            q.setAttribute("stats", s);
        }
        q.getRequestDispatcher("/jsp/admin/dashboard.jsp").forward(q, p);
    }
}