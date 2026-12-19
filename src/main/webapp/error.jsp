<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true"%>
<%@ page import="com.feedback.util.HtmlUtil" %>
<%
    String code = request.getParameter("code");
    if (code == null) code = "Error";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Error - Student Feedback System</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>

    <header class="navbar">
        <a href="<%= request.getContextPath() %>/index.jsp" class="nav-brand">
            <div class="nav-brand-icon">🎓</div>
            <span>FeedbackPortal</span>
        </a>
    </header>

    <main class="container">
        <div style="max-width: 500px; margin: 4rem auto; text-align: center;">
            <div class="card">
                <div style="font-size: 3rem; color: var(--danger); margin-bottom: 1rem;">⚠️</div>
                <h2 style="margin-bottom: 0.5rem;">Oops! An error occurred</h2>
                <p style="color: var(--text-secondary); margin-bottom: 1.5rem;">
                    Status Code: <strong><%= HtmlUtil.escape(code) %></strong>. The requested page or resource could not be processed.
                </p>
                <div style="display: flex; gap: 1rem; justify-content: center;">
                    <a href="<%= request.getContextPath() %>/index.jsp" class="btn btn-primary">Return to Homepage</a>
                    <a href="javascript:history.back()" class="btn btn-outline">Go Back</a>
                </div>
            </div>
        </div>
    </main>

    <footer>
        <p>&copy; 2026 Student Feedback System. Built with Java, JSP, JDBC, and MVC Architecture.</p>
    </footer>

</body>
</html>
