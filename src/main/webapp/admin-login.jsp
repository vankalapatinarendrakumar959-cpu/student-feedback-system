<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.feedback.model.Admin, com.feedback.util.HtmlUtil" %>
<%
    Admin adminUser = (Admin) session.getAttribute("adminUser");
    if (adminUser != null) {
        response.sendRedirect(request.getContextPath() + "/admin-dashboard");
        return;
    }
    String error = (String) request.getAttribute("errorMessage");
    String urlError = request.getParameter("error");
    if (urlError != null && error == null) {
        if ("unauthorized".equals(urlError)) {
            error = "Admin authentication required to access the dashboard.";
        }
    }
    String enteredUsername = (String) request.getAttribute("enteredUsername");
    if (enteredUsername == null) enteredUsername = "";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Administrator Login - Student Feedback System</title>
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
                <li><a href="<%= request.getContextPath() %>/student-login.jsp" class="nav-link">Student Portal</a></li>
            </ul>
        </nav>
    </header>

    <main class="container">
        <div class="auth-wrapper">
            <div class="card">
                <div style="text-align: center; margin-bottom: 1.5rem;">
                    <div class="card-icon icon-admin" style="margin: 0 auto 0.75rem;">🛡️</div>
                    <h2>Admin Portal Login</h2>
                    <p>Enter administrator credentials to view and manage feedback</p>
                </div>

                <% if (error != null) { %>
                    <div class="alert alert-danger">
                        <span><%= HtmlUtil.escape(error) %></span>
                    </div>
                <% } %>

                <form action="<%= request.getContextPath() %>/admin-login" method="POST">
                    <div class="form-group">
                        <label for="username" class="form-label">
                            Admin Username <span class="required">*</span>
                        </label>
                        <input type="text" id="username" name="username" class="form-control" 
                               placeholder="e.g. admin" value="<%= HtmlUtil.escape(enteredUsername) %>" required autofocus>
                    </div>

                    <div class="form-group">
                        <label for="password" class="form-label">
                            Password <span class="required">*</span>
                        </label>
                        <input type="password" id="password" name="password" class="form-control" 
                               placeholder="Enter admin password" required>
                    </div>

                    <div style="margin-top: 1.5rem;">
                        <button type="submit" class="btn btn-primary btn-block" style="background: #b45309;">
                            Access Admin Dashboard →
                        </button>
                    </div>
                </form>

                <div class="alert alert-info" style="margin-top: 1.5rem; font-size: 0.8rem;">
                    <div>
                        <strong>Default Admin Credentials:</strong><br>
                        Username: <code>admin</code> | Password: <code>admin123</code>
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
