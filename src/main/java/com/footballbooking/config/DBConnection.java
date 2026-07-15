package com.footballbooking.config;

import java.sql.*;

/** SQL Server configuration. Override with DB_URL, DB_USER, DB_PASSWORD environment variables. */
public final class DBConnection {
    static {
        try {
            Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        } catch (ClassNotFoundException e) {
            throw new IllegalStateException("Thiếu thư viện mssql-jdbc. Hãy Reload Maven và redeploy artifact.", e);
        }
    }
    private DBConnection() {}
    private static final String URL = System.getenv().getOrDefault("DB_URL", "jdbc:sqlserver://localhost:1433;databaseName=QuanLySanBong;encrypt=true;trustServerCertificate=true");
    private static final String USER = System.getenv().getOrDefault("DB_USER", "sa");
    private static final String PASSWORD = System.getenv().getOrDefault("DB_PASSWORD", "123456");
    public static Connection getConnection() throws SQLException { return DriverManager.getConnection(URL, USER, PASSWORD); }
}
