<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.feedback.model.Student, com.feedback.model.Feedback, com.feedback.util.HtmlUtil" %>
<%
    Student currentStudent = (Student) session.getAttribute("currentStudent");
    if (currentStudent == null) {
        response.sendRedirect(request.getContextPath() + "/student-login.jsp");
        return;
    }
    Feedback submitted = (Feedback) request.getAttribute("submittedFeedback");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Feedback Submitted - Student Feedback System</title>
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
                <li><span class="user-tag"><%= HtmlUtil.escape(currentStudent.getName()) %></span></li>
                <li><a href="<%= request.getContextPath() %>/feedback-form.jsp" class="nav-link">Feedback Form</a></li>
                <li><a href="<%= request.getContextPath() %>/feedback?action=history" class="nav-link">My Submissions</a></li>
                <li><a href="<%= request.getContextPath() %>/logout" class="btn btn-danger btn-sm">Logout</a></li>
            </ul>
        </nav>
    </header>

    <main class="container">
        <div style="max-width: 650px; margin: 2rem auto;">
            <div class="card" style="text-align: center;">
                <div style="width: 64px; height: 64px; border-radius: 50%; background: #dcfce7; color: #16a34a; font-size: 2rem; display: flex; align-items: center; justify-content: center; margin: 0 auto 1.25rem;">
                    ✓
                </div>
                <h2 style="color: var(--success); margin-bottom: 0.5rem;">Feedback Submitted Successfully!</h2>
                <p style="color: var(--text-secondary); margin-bottom: 1.5rem;">
                    Thank you, <strong><%= HtmlUtil.escape(currentStudent.getName()) %></strong>. Your feedback has been saved.
                </p>

                <% if (submitted != null) { %>
                    <div style="background: #f8fafc; border: 1px solid var(--border); border-radius: 8px; padding: 1.25rem; text-align: left; margin-bottom: 2rem;">
                        <h4 style="margin-bottom: 0.75rem; color: var(--dark);">Submission Summary</h4>
                        <div style="display: grid; grid-template-columns: 140px 1fr; gap: 0.5rem; font-size: 0.9rem;">
                            <span style="color: var(--text-secondary);">Roll Number:</span>
                            <strong><%= HtmlUtil.escape(submitted.getRollNo()) %></strong>

                            <span style="color: var(--text-secondary);">Course:</span>
                            <span><%= HtmlUtil.escape(submitted.getCourse()) %></span>

                            <span style="color: var(--text-secondary);">Subject / Topic:</span>
                            <span><%= HtmlUtil.escape(submitted.getSubject()) %></span>

                            <span style="color: var(--text-secondary);">Rating:</span>
                            <span class="stars">
                                <% for (int i = 0; i < submitted.getRating(); i++) { %>★<% } %>
                                (<%= submitted.getRating() %>/5)
                            </span>

                            <span style="color: var(--text-secondary);">Comments:</span>
                            <span style="white-space: pre-wrap; font-style: italic;">"<%= HtmlUtil.escape(submitted.getFeedbackText()) %>"</span>
                        </div>
                    </div>
                <% } %>

                <div style="display: flex; gap: 1rem; justify-content: center; flex-wrap: wrap;">
                    <a href="<%= request.getContextPath() %>/feedback-form.jsp" class="btn btn-primary">Submit Another Feedback</a>
                    <a href="<%= request.getContextPath() %>/feedback?action=history" class="btn btn-outline">View My Submissions</a>
                </div>
            </div>
        </div>
    </main>

    <footer>
        <p>&copy; 2026 Student Feedback System. Built with Java, JSP, JDBC, and MVC Architecture.</p>
    </footer>

</body>
</html>
