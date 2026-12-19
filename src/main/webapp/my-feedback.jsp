<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.feedback.model.Student, com.feedback.model.Feedback, com.feedback.util.HtmlUtil, java.util.List" %>
<%
    Student currentStudent = (Student) session.getAttribute("currentStudent");
    if (currentStudent == null) {
        response.sendRedirect(request.getContextPath() + "/student-login.jsp");
        return;
    }
    List<Feedback> myFeedbacks = (List<Feedback>) request.getAttribute("myFeedbacks");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Submissions - Student Feedback System</title>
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
                <li><span class="user-tag"><%= HtmlUtil.escape(currentStudent.getName()) %> (<%= HtmlUtil.escape(currentStudent.getRollNo()) %>)</span></li>
                <li><a href="<%= request.getContextPath() %>/feedback-form.jsp" class="nav-link">Feedback Form</a></li>
                <li><a href="<%= request.getContextPath() %>/feedback?action=history" class="nav-link" style="color: var(--primary); font-weight: 600;">My Submissions</a></li>
                <li><a href="<%= request.getContextPath() %>/logout" class="btn btn-danger btn-sm">Logout</a></li>
            </ul>
        </nav>
    </header>

    <main class="container">
        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 1.5rem; flex-wrap: wrap; gap: 1rem;">
            <div>
                <h2>My Submitted Feedbacks</h2>
                <p style="color: var(--text-secondary);">History of all academic feedback you have submitted</p>
            </div>
            <a href="<%= request.getContextPath() %>/feedback-form.jsp" class="btn btn-primary">+ New Feedback</a>
        </div>

        <div class="table-container">
            <div class="table-responsive">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Subject / Topic</th>
                            <th>Course</th>
                            <th>Rating</th>
                            <th>Feedback Comments</th>
                            <th>Date Submitted</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (myFeedbacks != null && !myFeedbacks.isEmpty()) { %>
                            <% for (Feedback f : myFeedbacks) { %>
                                <tr>
                                    <td><strong><%= HtmlUtil.escape(f.getSubject()) %></strong></td>
                                    <td><span class="badge badge-course"><%= HtmlUtil.escape(f.getCourse()) %></span></td>
                                    <td>
                                        <span class="stars">
                                            <% for (int s = 0; s < f.getRating(); s++) { %>★<% } %>
                                        </span>
                                        <span class="badge badge-rating"><%= f.getRating() %>/5</span>
                                    </td>
                                    <td style="max-width: 380px;"><%= HtmlUtil.escape(f.getFeedbackText()) %></td>
                                    <td style="color: var(--text-secondary); font-size: 0.85rem;"><%= f.getSubmittedAt() %></td>
                                </tr>
                            <% } %>
                        <% } else { %>
                            <tr>
                                <td colspan="5" style="text-align: center; padding: 2.5rem; color: var(--text-secondary);">
                                    You have not submitted any feedback yet. 
                                    <a href="<%= request.getContextPath() %>/feedback-form.jsp" style="color: var(--primary);">Submit your first feedback</a>!
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </main>

    <footer>
        <p>&copy; 2026 Student Feedback System. Built with Java, JSP, JDBC, and MVC Architecture.</p>
    </footer>

</body>
</html>
