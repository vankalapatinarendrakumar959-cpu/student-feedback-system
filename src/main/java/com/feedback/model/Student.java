package com.feedback.model;

import java.io.Serializable;
import java.sql.Timestamp;

/**
 * JavaBean representing a Student entity.
 * Encapsulates student data and follows standard JavaBean conventions:
 * - Implements Serializable
 * - Private fields
 * - Public default no-arg constructor
 * - Getters and Setters for all attributes
 */
public class Student implements Serializable {
    private static final long serialVersionUID = 1L;

    private int id;
    private String rollNo;
    private String name;
    private String email;
    private String course;
    private String password;
    private Timestamp createdAt;

    // Default no-argument constructor (required by JavaBean standard)
    public Student() {
    }

    // Parameterized constructor for registration
    public Student(String rollNo, String name, String email, String course, String password) {
        this.rollNo = rollNo;
        this.name = name;
        this.email = email;
        this.course = course;
        this.password = password;
    }

    // Full constructor including id and timestamp
    public Student(int id, String rollNo, String name, String email, String course, String password, Timestamp createdAt) {
        this.id = id;
        this.rollNo = rollNo;
        this.name = name;
        this.email = email;
        this.course = course;
        this.password = password;
        this.createdAt = createdAt;
    }

    // Getters and Setters
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getRollNo() {
        return rollNo;
    }

    public void setRollNo(String rollNo) {
        this.rollNo = rollNo != null ? rollNo.trim().toUpperCase() : null;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name != null ? name.trim() : null;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email != null ? email.trim() : null;
    }

    public String getCourse() {
        return course;
    }

    public void setCourse(String course) {
        this.course = course != null ? course.trim() : null;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    @Override
    public String toString() {
        return "Student{" +
                "id=" + id +
                ", rollNo='" + rollNo + '\'' +
                ", name='" + name + '\'' +
                ", email='" + email + '\'' +
                ", course='" + course + '\'' +
                ", createdAt=" + createdAt +
                '}';
    }
}
