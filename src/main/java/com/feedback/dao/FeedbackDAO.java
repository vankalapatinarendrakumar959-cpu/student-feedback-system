package com.feedback.dao;

import com.feedback.model.Feedback;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object (DAO) for Feedback entity operations.
 * Executes PreparedStatement SQL queries for:
 * - Insert feedback submitted by students
 * - Select all feedback entries for the Admin interface
 * - Filter feedback by Student Roll No or Course
 * - Calculate statistics (total submissions, average ratings)
 */
public class FeedbackDAO {

    /**
     * Inserts a new feedback record into the feedback table.
     * Uses PreparedStatement to prevent SQL injection.
     *
     * @param feedback The Feedback JavaBean containing form data
     * @return true if feedback is successfully saved, false otherwise
     */
    public boolean insertFeedback(Feedback feedback) {
        String sql = "INSERT INTO feedback (student_id, student_name, roll_no, course, subject, rating, feedback_text) VALUES (?, ?, ?, ?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, feedback.getStudentId());
            ps.setString(2, feedback.getStudentName());
            ps.setString(3, feedback.getRollNo());
            ps.setString(4, feedback.getCourse());
            ps.setString(5, feedback.getSubject());
            ps.setInt(6, feedback.getRating());
            ps.setString(7, feedback.getFeedbackText());

            int rowsAffected = ps.executeUpdate();
            if (rowsAffected > 0) {
                ResultSet rs = ps.getGeneratedKeys();
                if (rs.next()) {
                    feedback.setId(rs.getInt(1));
                }
                DBConnection.close(null, null, rs);
                return true;
            }
        } catch (SQLException e) {
            System.err.println("Error inserting feedback: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBConnection.close(conn, ps, null);
        }
        return false;
    }

    /**
     * Retrieves all feedback records ordered by submission date (newest first).
     *
     * @return List of Feedback objects
     */
    public List<Feedback> getAllFeedbacks() {
        List<Feedback> feedbackList = new ArrayList<>();
        String sql = "SELECT id, student_id, student_name, roll_no, course, subject, rating, feedback_text, submitted_at FROM feedback ORDER BY submitted_at DESC";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();

            while (rs.next()) {
                Feedback feedback = new Feedback();
                feedback.setId(rs.getInt("id"));
                feedback.setStudentId(rs.getInt("student_id"));
                feedback.setStudentName(rs.getString("student_name"));
                feedback.setRollNo(rs.getString("roll_no"));
                feedback.setCourse(rs.getString("course"));
                feedback.setSubject(rs.getString("subject"));
                feedback.setRating(rs.getInt("rating"));
                feedback.setFeedbackText(rs.getString("feedback_text"));
                feedback.setSubmittedAt(rs.getTimestamp("submitted_at"));

                feedbackList.add(feedback);
            }
        } catch (SQLException e) {
            System.err.println("Error fetching all feedback: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBConnection.close(conn, ps, rs);
        }
        return feedbackList;
    }

    /**
     * Retrieves feedback records submitted by a specific student (by Roll Number).
     *
     * @param rollNo Student roll number
     * @return List of Feedback JavaBeans
     */
    public List<Feedback> getFeedbacksByRollNo(String rollNo) {
        List<Feedback> feedbackList = new ArrayList<>();
        String sql = "SELECT id, student_id, student_name, roll_no, course, subject, rating, feedback_text, submitted_at FROM feedback WHERE UPPER(roll_no) = UPPER(?) ORDER BY submitted_at DESC";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, rollNo != null ? rollNo.trim() : "");
            rs = ps.executeQuery();

            while (rs.next()) {
                Feedback feedback = new Feedback();
                feedback.setId(rs.getInt("id"));
                feedback.setStudentId(rs.getInt("student_id"));
                feedback.setStudentName(rs.getString("student_name"));
                feedback.setRollNo(rs.getString("roll_no"));
                feedback.setCourse(rs.getString("course"));
                feedback.setSubject(rs.getString("subject"));
                feedback.setRating(rs.getInt("rating"));
                feedback.setFeedbackText(rs.getString("feedback_text"));
                feedback.setSubmittedAt(rs.getTimestamp("submitted_at"));

                feedbackList.add(feedback);
            }
        } catch (SQLException e) {
            System.err.println("Error fetching feedback by roll no: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBConnection.close(conn, ps, rs);
        }
        return feedbackList;
    }

    /**
     * Retrieves feedback records filtered by course name.
     *
     * @param course Course name to filter
     * @return List of Feedback JavaBeans
     */
    public List<Feedback> getFeedbacksByCourse(String course) {
        List<Feedback> feedbackList = new ArrayList<>();
        String sql = "SELECT id, student_id, student_name, roll_no, course, subject, rating, feedback_text, submitted_at FROM feedback WHERE course = ? ORDER BY submitted_at DESC";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, course != null ? course.trim() : "");
            rs = ps.executeQuery();

            while (rs.next()) {
                Feedback feedback = new Feedback();
                feedback.setId(rs.getInt("id"));
                feedback.setStudentId(rs.getInt("student_id"));
                feedback.setStudentName(rs.getString("student_name"));
                feedback.setRollNo(rs.getString("roll_no"));
                feedback.setCourse(rs.getString("course"));
                feedback.setSubject(rs.getString("subject"));
                feedback.setRating(rs.getInt("rating"));
                feedback.setFeedbackText(rs.getString("feedback_text"));
                feedback.setSubmittedAt(rs.getTimestamp("submitted_at"));

                feedbackList.add(feedback);
            }
        } catch (SQLException e) {
            System.err.println("Error filtering feedback by course: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBConnection.close(conn, ps, rs);
        }
        return feedbackList;
    }

    /**
     * Returns total count of feedback submissions.
     */
    public int getTotalFeedbackCount() {
        String sql = "SELECT COUNT(*) FROM feedback";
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

    /**
     * Calculates the overall average feedback rating across all submissions.
     */
    public double getAverageRating() {
        String sql = "SELECT AVG(rating) FROM feedback";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            if (rs.next()) {
                return Math.round(rs.getDouble(1) * 10.0) / 10.0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(conn, ps, rs);
        }
        return 0.0;
    }

    /**
     * Deletes a feedback record by its primary key ID (Admin action).
     */
    public boolean deleteFeedback(int id) {
        String sql = "DELETE FROM feedback WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error deleting feedback: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBConnection.close(conn, ps, null);
        }
        return false;
    }
}
