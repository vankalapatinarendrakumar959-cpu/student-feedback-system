package com.feedback.dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * JDBC Connection Utility class.
 * Establishes and manages connections to the MySQL database.
 */
public class DBConnection {

    // Database connection credentials (configurable)
    private static final String DB_DRIVER = "com.mysql.cj.jdbc.Driver";
    private static final String DB_URL = System.getProperty("db.url", 
            System.getenv().getOrDefault("DB_URL", "jdbc:mysql://localhost:3306/student_feedback_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8"));
    private static final String DB_USER = System.getProperty("db.user", 
            System.getenv().getOrDefault("DB_USER", "root"));
    private static final String DB_PASSWORD = System.getProperty("db.password", 
            System.getenv().getOrDefault("DB_PASSWORD", ""));

    static {
        try {
            Class.forName(DB_DRIVER);
        } catch (ClassNotFoundException e) {
            System.err.println("MySQL JDBC Driver not found: " + DB_DRIVER);
        }
    }

    /**
     * Obtains a new connection to the MySQL database.
     * @return Connection object
     * @throws SQLException if a database access error occurs
     */
    public static Connection getConnection() throws SQLException {
        try {
            return DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
        } catch (SQLException e) {
            System.err.println("Error establishing database connection to: " + DB_URL);
            throw e;
        }
    }

    /**
     * Safely closes the given database resources.
     */
    public static void close(Connection conn, Statement stmt, ResultSet rs) {
        if (rs != null) {
            try {
                rs.close();
            } catch (SQLException ignored) {}
        }
        if (stmt != null) {
            try {
                stmt.close();
            } catch (SQLException ignored) {}
        }
        if (conn != null) {
            try {
                conn.close();
            } catch (SQLException ignored) {}
        }
    }
}
