<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.feedback.util.HtmlUtil" %>
<%
    String error = (String) request.getAttribute("errorMessage");
    String regRollNo = (String) request.getAttribute("regRollNo");
    String regName = (String) request.getAttribute("regName");
    String regEmail = (String) request.getAttribute("regEmail");
    String regCourse = (String) request.getAttribute("regCourse");
    if (regRollNo == null) regRollNo = "";
    if (regName == null) regName = "";
    if (regEmail == null) regEmail = "";
    if (regCourse == null) regCourse = "";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Student Registration - Student Feedback System</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>

    <header class="navbar">
        <a href="<%= request.getContextPath() %>/index.jsp" class="nav-brand">
            <div class="nav-brand-icon">🎓</div>
            <span>FeedbackPortal</span>
        </a>
        <nav>
            <ul class="nav-links">
                <li><a href="<%= request.getContextPath() %>/index.jsp" class="nav-link">Home</a></li>
                <li><a href="<%= request.getContextPath() %>/student-login.jsp" class="nav-link">Student Login</a></li>
            </ul>
        </nav>
    </header>

    <main class="container">
        <div class="auth-wrapper" style="max-width: 540px;">
            <div class="card">
                <div style="text-align: center; margin-bottom: 1.5rem;">
                    <div class="card-icon icon-student" style="margin: 0 auto 0.75rem;">📝</div>
                    <h2>Create Student Account</h2>
                    <p>Register your details to participate in academic feedback</p>
                </div>

                <% if (error != null) { %>
                    <div class="alert alert-danger">
                        <span><%= HtmlUtil.escape(error) %></span>
                    </div>
                <% } %>

                <form action="<%= request.getContextPath() %>/student-register" method="POST">
                    <div class="form-group">
                        <label for="name" class="form-label">
                            Full Name <span class="required">*</span>
                        </label>
                        <input type="text" id="name" name="name" class="form-control" 
                               placeholder="e.g. John Doe" value="<%= HtmlUtil.escape(regName) %>" required autofocus>
                    </div>

                    <div class="form-group">
                        <label for="rollNo" class="form-label">
                            Roll Number / Student ID <span class="required">*</span>
                        </label>
                        <input type="text" id="rollNo" name="rollNo" class="form-control" 
                               placeholder="e.g. 2026CS201" value="<%= HtmlUtil.escape(regRollNo) %>" required>
                    </div>

                    <div class="form-group">
                        <label for="email" class="form-label">
                            Email Address <span class="required">*</span>
                        </label>
                        <input type="email" id="email" name="email" class="form-control" 
                               placeholder="e.g. john.doe@university.edu" value="<%= HtmlUtil.escape(regEmail) %>" required>
                    </div>

                    <div class="form-group">
                        <label for="course" class="form-label">
                            Enrolled Course <span class="required">*</span>
                        </label>
                        <select id="course" name="course" class="form-control" required>
                            <option value="">-- Select Your Course --</option>
                            <option value="B.Tech Computer Science" <%= "B.Tech Computer Science".equals(regCourse) ? "selected" : "" %>>B.Tech Computer Science</option>
                            <option value="B.Tech Information Technology" <%= "B.Tech Information Technology".equals(regCourse) ? "selected" : "" %>>B.Tech Information Technology</option>
                            <option value="B.Tech Electronics & Comm" <%= "B.Tech Electronics & Comm".equals(regCourse) ? "selected" : "" %>>B.Tech Electronics & Comm</option>
                            <option value="Master of Computer Applications (MCA)" <%= "Master of Computer Applications (MCA)".equals(regCourse) ? "selected" : "" %>>Master of Computer Applications (MCA)</option>
                            <option value="B.Sc Computer Science" <%= "B.Sc Computer Science".equals(regCourse) ? "selected" : "" %>>B.Sc Computer Science</option>
                            <option value="Business Administration (MBA)" <%= "Business Administration (MBA)".equals(regCourse) ? "selected" : "" %>>Business Administration (MBA)</option>
                        </select>
                    </div>

                    <div class="form-group">
                        <label for="password" class="form-label">
                            Password <span class="required">*</span>
                        </label>
                        <input type="password" id="password" name="password" class="form-control" 
                               placeholder="Minimum 6 characters" required>
                    </div>

                    <div class="form-group">
                        <label for="confirmPassword" class="form-label">
                            Confirm Password <span class="required">*</span>
                        </label>
                        <input type="password" id="confirmPassword" name="confirmPassword" class="form-control" 
                               placeholder="Re-enter password" required>
                    </div>

                    <div style="margin-top: 1.5rem;">
                        <button type="submit" class="btn btn-primary btn-block">Register Account →</button>
                    </div>
                </form>

                <div style="margin-top: 1.5rem; text-align: center; font-size: 0.9rem; color: var(--text-secondary);">
                    Already registered? 
                    <a href="<%= request.getContextPath() %>/student-login.jsp" style="color: var(--primary); font-weight: 600; text-decoration: none;">Sign in here</a>
                </div>
            </div>
        </div>
    </main>

    <footer>
        <p>&copy; 2026 Student Feedback System. Built with Java, JSP, JDBC, and MVC Architecture.</p>
    </footer>

</body>
</html>
