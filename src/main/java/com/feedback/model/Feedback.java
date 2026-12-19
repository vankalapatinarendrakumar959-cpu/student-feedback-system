package com.feedback.model;

import java.io.Serializable;
import java.sql.Timestamp;

/**
 * JavaBean representing a Student Feedback entity.
 * Encapsulates feedback submission form data.
 */
public class Feedback implements Serializable {
    private static final long serialVersionUID = 1L;

    private int id;
    private int studentId;
    private String studentName;
    private String rollNo;
    private String course;
    private String subject;
    private int rating;
    private String feedbackText;
    private Timestamp submittedAt;

    // Default no-argument constructor
    public Feedback() {
    }

    // Parameterized constructor for form submission
    public Feedback(int studentId, String studentName, String rollNo, String course, String subject, int rating, String feedbackText) {
        this.studentId = studentId;
        this.studentName = studentName;
        this.rollNo = rollNo;
        this.course = course;
        this.subject = subject;
        this.rating = rating;
        this.feedbackText = feedbackText;
    }

    // Full constructor
    public Feedback(int id, int studentId, String studentName, String rollNo, String course, String subject, int rating, String feedbackText, Timestamp submittedAt) {
        this.id = id;
        this.studentId = studentId;
        this.studentName = studentName;
        this.rollNo = rollNo;
        this.course = course;
        this.subject = subject;
        this.rating = rating;
        this.feedbackText = feedbackText;
        this.submittedAt = submittedAt;
    }

    // Getters and Setters
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getStudentId() {
        return studentId;
    }

    public void setStudentId(int studentId) {
        this.studentId = studentId;
    }

    public String getStudentName() {
        return studentName;
    }

    public void setStudentName(String studentName) {
        this.studentName = studentName != null ? studentName.trim() : null;
    }

    public String getRollNo() {
        return rollNo;
    }

    public void setRollNo(String rollNo) {
        this.rollNo = rollNo != null ? rollNo.trim().toUpperCase() : null;
    }

    public String getCourse() {
        return course;
    }

    public void setCourse(String course) {
        this.course = course != null ? course.trim() : null;
    }

    public String getSubject() {
        return subject;
    }

    public void setSubject(String subject) {
        this.subject = subject != null ? subject.trim() : null;
    }

    public int getRating() {
        return rating;
    }

    public void setRating(int rating) {
        this.rating = rating;
    }

    public String getFeedbackText() {
        return feedbackText;
    }

    public void setFeedbackText(String feedbackText) {
        this.feedbackText = feedbackText != null ? feedbackText.trim() : null;
    }

    public Timestamp getSubmittedAt() {
        return submittedAt;
    }

    public void setSubmittedAt(Timestamp submittedAt) {
        this.submittedAt = submittedAt;
    }

    @Override
    public String toString() {
        return "Feedback{" +
                "id=" + id +
                ", studentId=" + studentId +
                ", studentName='" + studentName + '\'' +
                ", rollNo='" + rollNo + '\'' +
                ", course='" + course + '\'' +
                ", subject='" + subject + '\'' +
                ", rating=" + rating +
                ", feedbackText='" + feedbackText + '\'' +
                ", submittedAt=" + submittedAt +
                '}';
    }
}
