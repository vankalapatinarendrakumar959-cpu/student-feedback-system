package com.feedback.dao;

import com.feedback.model.Admin;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * Data Access Object (DAO) for Admin authentication and management.
 */
public class AdminDAO {

    /**
     * Authenticates an admin using username and password.
     * Uses PreparedStatement to prevent SQL injection.
     *
     * @param username Admin username
     * @param password Admin password
     * @return Admin JavaBean if credentials are valid, null otherwise
     */
    public Admin authenticate(String username, String password) {
        String sql = "SELECT id, username, password, full_name, email, created_at FROM admin WHERE username = ? AND password = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, username != null ? username.trim() : "");
            ps.setString(2, password);

            rs = ps.executeQuery();
            if (rs.next()) {
                Admin admin = new Admin();
                admin.setId(rs.getInt("id"));
                admin.setUsername(rs.getString("username"));
                admin.setPassword(rs.getString("password"));
                admin.setFullName(rs.getString("full_name"));
                admin.setEmail(rs.getString("email"));
                admin.setCreatedAt(rs.getTimestamp("created_at"));
                return admin;
            }
        } catch (SQLException e) {
            System.err.println("Error authenticating admin: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBConnection.close(conn, ps, rs);
        }
        return null;
    }
}
