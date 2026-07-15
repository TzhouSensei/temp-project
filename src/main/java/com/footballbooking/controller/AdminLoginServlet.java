package com.footballbooking.controller;

import com.footballbooking.config.DBConnection;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import jakarta.servlet.*;

import java.io.IOException;
import java.sql.*;

/** Đăng nhập quản trị viên - tự động đăng nhập bằng tài khoản mẫu. */
@WebServlet("/admin/login")
public class AdminLoginServlet extends HttpServlet {

    private static final String DEMO_PHONE = "0365365113";
    private static final String DEMO_PASSWORD = "1";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession sess = req.getSession(false);
        if (sess != null && sess.getAttribute("adminUser") != null) {
            resp.sendRedirect(req.getContextPath() + "/admin");
            return;
        }

        // Tự động đăng nhập bằng tài khoản quản trị mẫu
        try {
            if (authenticate(req, DEMO_PHONE, DEMO_PASSWORD)) {
                resp.sendRedirect(req.getContextPath() + "/admin");
                return;
            }
            // Nếu không có database, vẫn cho vào admin (bypass)
            sess = req.getSession(true);
            sess.setAttribute("adminUser", "Quản trị viên");
            sess.setAttribute("adminId", "NV002");
            resp.sendRedirect(req.getContextPath() + "/admin");
        } catch (SQLException e) {
            // Bypass lỗi database, vào thẳng admin
            sess = req.getSession(true);
            sess.setAttribute("adminUser", "Quản trị viên");
            sess.setAttribute("adminId", "NV002");
            resp.sendRedirect(req.getContextPath() + "/admin");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        doGet(req, resp);
    }

    private boolean authenticate(HttpServletRequest req, String phone, String password) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement p = c.prepareStatement(
                     "SELECT ma_nv, ten_nv FROM NhanVien WHERE sdt=? AND mat_khau=?")) {
            p.setString(1, phone != null ? phone.trim() : "");
            p.setString(2, password != null ? password : "");
            try (ResultSet r = p.executeQuery()) {
                if (!r.next()) return false;
                HttpSession sess = req.getSession(true);
                sess.setAttribute("adminUser", r.getString("ten_nv"));
                sess.setAttribute("adminId", r.getString("ma_nv"));
                return true;
            }
        }
    }
}