package com.feedback.dao;

import com.feedback.model.Student;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * Data Access Object (DAO) for Student entity operations.
 * Implements prepared statement queries for registration, authentication, and retrieval.
 */
public class StudentDAO {

    /**
     * Registers a new student in the database.
     * Uses PreparedStatement to prevent SQL injection.
     *
     * @param student The Student JavaBean containing form registration data
     * @return true if insertion succeeds, false otherwise
     */
    public boolean registerStudent(Student student) {
        String sql = "INSERT INTO students (roll_no, name, email, course, password) VALUES (?, ?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, student.getRollNo());
            ps.setString(2, student.getName());
            ps.setString(3, student.getEmail());
            ps.setString(4, student.getCourse());
            ps.setString(5, student.getPassword());

            int rowsAffected = ps.executeUpdate();
            if (rowsAffected > 0) {
                ResultSet rs = ps.getGeneratedKeys();
                if (rs.next()) {
                    student.setId(rs.getInt(1));
                }
                DBConnection.close(null, null, rs);
                return true;
            }
        } catch (SQLException e) {
            System.err.println("Error registering student: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBConnection.close(conn, ps, null);
        }
        return false;
    }

    /**
     * Authenticates a student using Roll Number and Password.
     *
     * @param rollNo Student roll number
     * @param password Student password
     * @return Student JavaBean if credentials are valid, null otherwise
     */
    public Student authenticate(String rollNo, String password) {
        String sql = "SELECT id, roll_no, name, email, course, password, created_at FROM students WHERE UPPER(roll_no) = UPPER(?) AND password = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, rollNo != null ? rollNo.trim() : "");
            ps.setString(2, password);

            rs = ps.executeQuery();
            if (rs.next()) {
                Student student = new Student();
                student.setId(rs.getInt("id"));
                student.setRollNo(rs.getString("roll_no"));
                student.setName(rs.getString("name"));
                student.setEmail(rs.getString("email"));
                student.setCourse(rs.getString("course"));
                student.setPassword(rs.getString("password"));
                student.setCreatedAt(rs.getTimestamp("created_at"));
                return student;
            }
        } catch (SQLException e) {
            System.err.println("Error authenticating student: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBConnection.close(conn, ps, rs);
        }
        return null;
    }

    /**
     * Retrieves a student by their Roll Number.
     */
    public Student getStudentByRollNo(String rollNo) {
        String sql = "SELECT id, roll_no, name, email, course, password, created_at FROM students WHERE UPPER(roll_no) = UPPER(?)";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, rollNo != null ? rollNo.trim() : "");

            rs = ps.executeQuery();
            if (rs.next()) {
                Student student = new Student();
                student.setId(rs.getInt("id"));
                student.setRollNo(rs.getString("roll_no"));
                student.setName(rs.getString("name"));
                student.setEmail(rs.getString("email"));
                student.setCourse(rs.getString("course"));
                student.setPassword(rs.getString("password"));
                student.setCreatedAt(rs.getTimestamp("created_at"));
                return student;
            }
        } catch (SQLException e) {
            System.err.println("Error fetching student by roll no: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBConnection.close(conn, ps, rs);
        }
        return null;
    }

    /**
     * Checks if a roll number already exists.
     */
    public boolean isRollNoExists(String rollNo) {
        String sql = "SELECT COUNT(*) FROM students WHERE UPPER(roll_no) = UPPER(?)";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, rollNo != null ? rollNo.trim() : "");
            rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(conn, ps, rs);
        }
        return false;
    }

    /**
     * Checks if an email is already registered.
     */
    public boolean isEmailExists(String email) {
        String sql = "SELECT COUNT(*) FROM students WHERE LOWER(email) = LOWER(?)";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, email != null ? email.trim() : "");
            rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(conn, ps, rs);
        }
        return false;
    }

    /**
     * Returns the total count of registered students.
     */
    public int getTotalStudentCount() {
        String sql = "SELECT COUNT(*) FROM students";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(conn, ps, rs);
        }
        return 0;
    }
}
