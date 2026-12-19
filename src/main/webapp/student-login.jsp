<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.feedback.model.Student, com.feedback.util.HtmlUtil" %>
<%
    Student currentStudent = (Student) session.getAttribute("currentStudent");
    if (currentStudent != null) {
        response.sendRedirect(request.getContextPath() + "/feedback-form.jsp");
        return;
    }
    String error = (String) request.getAttribute("errorMessage");
    String urlError = request.getParameter("error");
    if (urlError != null && error == null) {
        if ("session_expired".equals(urlError)) {
            error = "Your session has expired. Please log in again.";
        } else if ("unauthorized".equals(urlError)) {
            error = "Please log in with your Student account to access that page.";
        }
    }
    String enteredRollNo = (String) request.getAttribute("enteredRollNo");
    if (enteredRollNo == null) enteredRollNo = "";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Student Login - Student Feedback System</title>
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
                <li><a href="<%= request.getContextPath() %>/admin-login.jsp" class="nav-link">Admin Portal</a></li>
            </ul>
        </nav>
    </header>

    <main class="container">
        <div class="auth-wrapper">
            <div class="card">
                <div style="text-align: center; margin-bottom: 1.5rem;">
                    <div class="card-icon icon-student" style="margin: 0 auto 0.75rem;">👤</div>
                    <h2>Student Login</h2>
                    <p>Enter your credentials to access the feedback portal</p>
                </div>

                <% if (error != null) { %>
                    <div class="alert alert-danger">
                        <span><%= HtmlUtil.escape(error) %></span>
                    </div>
                <% } %>

                <form action="<%= request.getContextPath() %>/student-login" method="POST">
                    <div class="form-group">
                        <label for="rollNo" class="form-label">
                            Student Roll Number <span class="required">*</span>
                        </label>
                        <input type="text" id="rollNo" name="rollNo" class="form-control" 
                               placeholder="e.g. 2026CS101" value="<%= HtmlUtil.escape(enteredRollNo) %>" required autofocus>
                    </div>

                    <div class="form-group">
                        <label for="password" class="form-label">
                            Password <span class="required">*</span>
                        </label>
                        <input type="password" id="password" name="password" class="form-control" 
                               placeholder="Enter your password" required>
                    </div>

                    <div style="margin-top: 1.5rem;">
                        <button type="submit" class="btn btn-primary btn-block">Log In →</button>
                    </div>
                </form>

                <div style="margin-top: 1.5rem; text-align: center; font-size: 0.9rem; color: var(--text-secondary);">
                    Don't have an account yet? 
                    <a href="<%= request.getContextPath() %>/student-register.jsp" style="color: var(--primary); font-weight: 600; text-decoration: none;">Register here</a>
                </div>

                <!-- Demo helper -->
                <div class="alert alert-info" style="margin-top: 1.5rem; font-size: 0.8rem;">
                    <div>
                        <strong>Demo Credentials:</strong><br>
                        Roll No: <code>2026CS101</code> | Password: <code>password123</code>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <footer>
        <p>&copy; 2026 Student Feedback System. Built with Java, JSP, JDBC, and MVC Architecture.</p>
    </footer>

</body>
</html>
