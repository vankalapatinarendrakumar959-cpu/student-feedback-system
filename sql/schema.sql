-- ==========================================================
-- Student Feedback System - Database Schema & Initial Data
-- Database: MySQL
-- ==========================================================

DROP DATABASE IF EXISTS student_feedback_db;
CREATE DATABASE student_feedback_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE student_feedback_db;

-- ----------------------------------------------------------
-- 1. Students Table
-- ----------------------------------------------------------
CREATE TABLE students (
    id INT AUTO_INCREMENT PRIMARY KEY,
    roll_no VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    course VARCHAR(100) NOT NULL,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ----------------------------------------------------------
-- 2. Admin Table
-- ----------------------------------------------------------
CREATE TABLE admin (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ----------------------------------------------------------
-- 3. Feedback Table
-- ----------------------------------------------------------
CREATE TABLE feedback (
    id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    student_name VARCHAR(100) NOT NULL,
    roll_no VARCHAR(50) NOT NULL,
    course VARCHAR(100) NOT NULL,
    subject VARCHAR(100) NOT NULL,
    rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    feedback_text TEXT NOT NULL,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_student FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE
);

-- ----------------------------------------------------------
-- Seed Data
-- ----------------------------------------------------------

-- Default Admin Credentials:
-- Username: admin
-- Password: admin123
INSERT INTO admin (username, password, full_name, email) VALUES
('admin', 'admin123', 'System Administrator', 'admin@feedback.edu');

-- Sample Students (Passwords are plain/demo; in real prod use bcrypt/hash):
-- Passwords: password123
INSERT INTO students (roll_no, name, email, course, password) VALUES
('2026CS101', 'Rahul Sharma', 'rahul.sharma@feedback.edu', 'B.Tech Computer Science', 'password123'),
('2026IT102', 'Priya Patel', 'priya.patel@feedback.edu', 'B.Tech Information Technology', 'password123'),
('2026EC103', 'Aman Verma', 'aman.verma@feedback.edu', 'B.Tech Electronics & Comm', 'password123');

-- Sample Feedback Entries
INSERT INTO feedback (student_id, student_name, roll_no, course, subject, rating, feedback_text) VALUES
(1, 'Rahul Sharma', '2026CS101', 'B.Tech Computer Science', 'Data Structures & Algorithms', 5, 'The practical lab sessions and explanations of dynamic programming concepts were outstanding.'),
(2, 'Priya Patel', '2026IT102', 'B.Tech Information Technology', 'Database Management Systems', 4, 'Very insightful lectures on normalization and indexing. Would appreciate more hands-on NoSQL assignments.'),
(3, 'Aman Verma', '2026EC103', 'B.Tech Electronics & Comm', 'Signals and Systems', 3, 'Course content is well-structured, but the pacing of Fourier Transform analysis was a bit fast.');

-- Verify tables and counts
SELECT 'Students Count' AS Table_Name, COUNT(*) AS Total FROM students
UNION ALL
SELECT 'Admin Count', COUNT(*) FROM admin
UNION ALL
SELECT 'Feedback Count', COUNT(*) FROM feedback;
