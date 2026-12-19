<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.feedback.model.Student, com.feedback.util.HtmlUtil" %>
<%
    // Session check for student authentication
    Student currentStudent = (Student) session.getAttribute("currentStudent");
    if (currentStudent == null) {
        response.sendRedirect(request.getContextPath() + "/student-login.jsp?error=unauthorized");
        return;
    }

    String error = (String) request.getAttribute("errorMessage");
    String prevSubject = (String) request.getAttribute("prevSubject");
    String prevRating = (String) request.getAttribute("prevRating");
    String prevFeedback = (String) request.getAttribute("prevFeedback");
    String msg = request.getParameter("msg");

    if (prevSubject == null) prevSubject = "";
    if (prevRating == null) prevRating = "5";
    if (prevFeedback == null) prevFeedback = "";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Submit Feedback - Student Feedback System</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>

    <!-- Header Navigation -->
    <header class="navbar">
        <a href="<%= request.getContextPath() %>/index.jsp" class="nav-brand">
            <div class="nav-brand-icon">🎓</div>
            <span>FeedbackPortal</span>
        </a>
        <nav>
            <ul class="nav-links">
                <li><span class="user-tag"><%= HtmlUtil.escape(currentStudent.getName()) %> (<%= HtmlUtil.escape(currentStudent.getRollNo()) %>)</span></li>
                <li><a href="<%= request.getContextPath() %>/feedback-form.jsp" class="nav-link" style="color: var(--primary); font-weight: 600;">Feedback Form</a></li>
                <li><a href="<%= request.getContextPath() %>/feedback?action=history" class="nav-link">My Submissions</a></li>
                <li><a href="<%= request.getContextPath() %>/logout" class="btn btn-danger btn-sm">Logout</a></li>
            </ul>
        </nav>
    </header>

    <main class="container">

        <% if ("registered".equals(msg)) { %>
            <div class="alert alert-success">
                <span>Welcome, <strong><%= HtmlUtil.escape(currentStudent.getName()) %></strong>. Your account has been registered.</span>
            </div>
        <% } %>

        <% if (error != null) { %>
            <div class="alert alert-danger">
                <span><%= HtmlUtil.escape(error) %></span>
            </div>
        <% } %>

        <div style="max-width: 720px; margin: 1.5rem auto;">
            <div class="card">
                <div style="border-bottom: 1px solid var(--border); padding-bottom: 1rem; margin-bottom: 1.5rem;">
                    <h2>Student Feedback Form</h2>
                    <p style="margin-bottom: 0;">Please provide constructive feedback regarding your course, faculty, or curriculum.</p>
                </div>

                <!-- Form submission via POST to FeedbackServlet (/feedback) -->
                <form action="<%= request.getContextPath() %>/feedback" method="POST" id="feedbackForm">
                    
                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 1rem;">
                        <!-- Student Name Field -->
                        <div class="form-group">
                            <label for="studentName" class="form-label">
                                Student Name <span class="required">*</span>
                            </label>
                            <input type="text" id="studentName" name="studentName" class="form-control" 
                                   value="<%= HtmlUtil.escape(currentStudent.getName()) %>" readonly>
                            <div class="form-hint">Pre-filled from your profile</div>
                        </div>

                        <!-- Roll Number Field -->
                        <div class="form-group">
                            <label for="rollNo" class="form-label">
                                Roll Number <span class="required">*</span>
                            </label>
                            <input type="text" id="rollNo" name="rollNo" class="form-control" 
                                   value="<%= HtmlUtil.escape(currentStudent.getRollNo()) %>" readonly>
                            <div class="form-hint">Associated with your student ID</div>
                        </div>
                    </div>

                    <!-- Course Field -->
                    <div class="form-group">
                        <label for="course" class="form-label">
                            Enrolled Course <span class="required">*</span>
                        </label>
                        <input type="text" id="course" name="course" class="form-control" 
                               value="<%= HtmlUtil.escape(currentStudent.getCourse()) %>" readonly>
                    </div>

                    <!-- Subject / Academic Category -->
                    <div class="form-group">
                        <label for="subject" class="form-label">
                            Subject / Module / Faculty Name <span class="required">*</span>
                        </label>
                        <input type="text" id="subject" name="subject" class="form-control" 
                               placeholder="e.g. Data Structures, Database Systems, Lab Facilities" 
                               value="<%= HtmlUtil.escape(prevSubject) %>" required>
                    </div>

                    <!-- Rating Field (1 to 5 Stars) -->
                    <div class="form-group">
                        <label class="form-label">
                            Rating Score <span class="required">*</span>
                        </label>
                        <div class="rating-group">
                            <input type="radio" id="star5" name="rating" value="5" <%= "5".equals(prevRating) ? "checked" : "" %>>
                            <label for="star5" title="5 Stars - Excellent">★</label>

                            <input type="radio" id="star4" name="rating" value="4" <%= "4".equals(prevRating) ? "checked" : "" %>>
                            <label for="star4" title="4 Stars - Very Good">★</label>

                            <input type="radio" id="star3" name="rating" value="3" <%= "3".equals(prevRating) ? "checked" : "" %>>
                            <label for="star3" title="3 Stars - Good">★</label>

                            <input type="radio" id="star2" name="rating" value="2" <%= "2".equals(prevRating) ? "checked" : "" %>>
                            <label for="star2" title="2 Stars - Fair">★</label>

                            <input type="radio" id="star1" name="rating" value="1" <%= "1".equals(prevRating) ? "checked" : "" %>>
                            <label for="star1" title="1 Star - Poor">★</label>
                        </div>
                        <div class="form-hint">Click a star to rate (1 = Poor, 5 = Excellent)</div>
                    </div>

                    <!-- Feedback Textarea -->
                    <div class="form-group">
                        <label for="feedbackText" class="form-label">
                            Detailed Feedback Comments <span class="required">*</span>
                        </label>
                        <textarea id="feedbackText" name="feedbackText" class="form-control" 
                                  placeholder="Describe your learning experience, what worked well, and suggestions for improvement..." 
                                  required minlength="10"><%= HtmlUtil.escape(prevFeedback) %></textarea>
                        <div style="display: flex; justify-content: space-between; font-size: 0.8rem; color: var(--text-secondary); margin-top: 0.35rem;">
                            <span>Minimum 10 characters</span>
                            <span>Characters: <strong id="charCount">0</strong></span>
                        </div>
                    </div>

                    <div style="margin-top: 2rem; display: flex; gap: 1rem;">
                        <button type="submit" class="btn btn-primary" style="flex: 2;">Submit Feedback →</button>
                        <button type="reset" class="btn btn-outline" style="flex: 1;">Reset</button>
                    </div>

                </form>
            </div>
        </div>

    </main>

    <footer>
        <p>&copy; 2026 Student Feedback System. Built with Java, JSP, JDBC, and MVC Architecture.</p>
    </footer>

    <script src="<%= request.getContextPath() %>/js/main.js"></script>
</body>
</html>
