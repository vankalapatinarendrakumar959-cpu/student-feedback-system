<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.feedback.model.Admin, com.feedback.model.Feedback, com.feedback.util.HtmlUtil, java.util.List" %>
<%
    // Admin session verification
    Admin adminUser = (Admin) session.getAttribute("adminUser");
    if (adminUser == null) {
        response.sendRedirect(request.getContextPath() + "/admin-login.jsp?error=unauthorized");
        return;
    }

    List<Feedback> feedbackList = (List<Feedback>) request.getAttribute("feedbackList");
    Integer totalFeedbacks = (Integer) request.getAttribute("totalFeedbacks");
    Integer totalStudents = (Integer) request.getAttribute("totalStudents");
    Double averageRating = (Double) request.getAttribute("averageRating");
    String selectedCourse = (String) request.getAttribute("selectedCourse");

    if (totalFeedbacks == null) totalFeedbacks = 0;
    if (totalStudents == null) totalStudents = 0;
    if (averageRating == null) averageRating = 0.0;
    if (selectedCourse == null) selectedCourse = "ALL";

    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - Student Feedback System</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>

    <!-- Header Navigation -->
    <header class="navbar">
        <a href="<%= request.getContextPath() %>/index.jsp" class="nav-brand">
            <div class="nav-brand-icon" style="background: #b45309;">🛡️</div>
            <span>FeedbackPortal <small style="font-size: 0.75rem; color: #b45309; font-weight: 700;">[ADMIN]</small></span>
        </a>
        <nav>
            <ul class="nav-links">
                <li><span class="user-tag" style="background: #fef3c7; color: #b45309;">Admin: <%= HtmlUtil.escape(adminUser.getUsername()) %> (<%= HtmlUtil.escape(adminUser.getFullName()) %>)</span></li>
                <li><a href="<%= request.getContextPath() %>/admin-dashboard" class="nav-link" style="color: var(--primary); font-weight: 600;">Feedbacks</a></li>
                <li><a href="<%= request.getContextPath() %>/logout" class="btn btn-danger btn-sm">Logout</a></li>
            </ul>
        </nav>
    </header>

    <main class="container">

        <% if ("deleted".equals(msg)) { %>
            <div class="alert alert-success">
                <span>✓ Feedback record deleted successfully.</span>
            </div>
        <% } %>

        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 2rem; flex-wrap: wrap; gap: 1rem;">
            <div>
                <h2>Feedback Analytics & Management</h2>
                <p style="color: var(--text-secondary);">Real-time overview of student evaluations retrieved using SQL PreparedStatements</p>
            </div>
            <div>
                <button type="button" onclick="exportTableToCSV('Student_Feedback_Report.csv')" class="btn btn-outline" style="border-color: #cbd5e1;">
                    📥 Export CSV Report
                </button>
            </div>
        </div>

        <!-- Metric KPI Cards -->
        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon" style="background: #dbeafe; color: #1d4ed8;">📋</div>
                <div class="stat-info">
                    <h3><%= totalFeedbacks %></h3>
                    <p>Total Feedback Submissions</p>
                </div>
            </div>

            <div class="stat-card">
                <div class="stat-icon" style="background: #dcfce7; color: #15803d;">👥</div>
                <div class="stat-info">
                    <h3><%= totalStudents %></h3>
                    <p>Registered Students</p>
                </div>
            </div>

            <div class="stat-card">
                <div class="stat-icon" style="background: #fef3c7; color: #b45309;">⭐</div>
                <div class="stat-info">
                    <h3><%= averageRating %> <small style="font-size: 1rem; color: var(--text-secondary);">/ 5.0</small></h3>
                    <p>Average Satisfaction Rating</p>
                </div>
            </div>
        </div>

        <!-- Filter & Search Toolbar -->
        <div class="table-container">
            <div class="table-header">
                <div class="table-title">
                    Submitted Feedbacks (<%= (feedbackList != null ? feedbackList.size() : 0) %>)
                </div>

                <div class="table-actions">
                    <!-- Filter by Course -->
                    <form action="<%= request.getContextPath() %>/admin-dashboard" method="GET" style="display: flex; gap: 0.5rem; align-items: center;">
                        <label for="courseFilter" style="font-size: 0.85rem; font-weight: 600; color: var(--text-secondary);">Course:</label>
                        <select name="courseFilter" id="courseFilter" class="form-control" style="padding: 0.45rem 0.75rem; font-size: 0.85rem; width: auto;" onchange="this.form.submit()">
                            <option value="ALL" <%= "ALL".equals(selectedCourse) ? "selected" : "" %>>All Courses</option>
                            <option value="B.Tech Computer Science" <%= "B.Tech Computer Science".equals(selectedCourse) ? "selected" : "" %>>B.Tech Computer Science</option>
                            <option value="B.Tech Information Technology" <%= "B.Tech Information Technology".equals(selectedCourse) ? "selected" : "" %>>B.Tech Information Technology</option>
                            <option value="B.Tech Electronics & Comm" <%= "B.Tech Electronics & Comm".equals(selectedCourse) ? "selected" : "" %>>B.Tech Electronics & Comm</option>
                            <option value="Master of Computer Applications (MCA)" <%= "Master of Computer Applications (MCA)".equals(selectedCourse) ? "selected" : "" %>>Master of Computer Applications (MCA)</option>
                            <option value="B.Sc Computer Science" <%= "B.Sc Computer Science".equals(selectedCourse) ? "selected" : "" %>>B.Sc Computer Science</option>
                            <option value="Business Administration (MBA)" <%= "Business Administration (MBA)".equals(selectedCourse) ? "selected" : "" %>>Business Administration (MBA)</option>
                        </select>
                    </form>

                    <!-- Instant Search Filter -->
                    <input type="text" id="tableSearch" class="search-input" placeholder="🔍 Search student, roll no, or text...">
                </div>
            </div>

            <!-- Table of Feedback Data -->
            <div class="table-responsive">
                <table class="data-table" id="feedbackTable">
                    <thead>
                        <tr>
                            <th style="width: 50px;">#ID</th>
                            <th>Student Name</th>
                            <th>Roll Number</th>
                            <th>Course</th>
                            <th>Subject / Area</th>
                            <th>Rating</th>
                            <th>Feedback Comments</th>
                            <th>Submitted Date</th>
                            <th style="text-align: center;">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (feedbackList != null && !feedbackList.isEmpty()) { %>
                            <% for (Feedback f : feedbackList) { %>
                                <tr>
                                    <td style="color: var(--text-secondary); font-weight: bold;"><%= f.getId() %></td>
                                    <td><strong><%= HtmlUtil.escape(f.getStudentName()) %></strong></td>
                                    <td><code><%= HtmlUtil.escape(f.getRollNo()) %></code></td>
                                    <td><span class="badge badge-course"><%= HtmlUtil.escape(f.getCourse()) %></span></td>
                                    <td><%= HtmlUtil.escape(f.getSubject()) %></td>
                                    <td>
                                        <span class="stars">
                                            <% for (int s = 0; s < f.getRating(); s++) { %>★<% } %>
                                        </span>
                                        <span class="badge badge-rating"><%= f.getRating() %>/5</span>
                                    </td>
                                    <td style="max-width: 320px; line-height: 1.4;">
                                        <%= HtmlUtil.escape(f.getFeedbackText()) %>
                                    </td>
                                    <td style="color: var(--text-secondary); font-size: 0.8rem; white-space: nowrap;">
                                        <%= f.getSubmittedAt() %>
                                    </td>
                                    <td style="text-align: center;">
                                        <form action="<%= request.getContextPath() %>/admin-dashboard" method="POST" onsubmit="return confirm('Are you sure you want to delete feedback #<%= f.getId() %>?');" style="display: inline;">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="feedbackId" value="<%= f.getId() %>">
                                            <button type="submit" class="btn btn-danger btn-sm" title="Delete Feedback">🗑️</button>
                                        </form>
                                    </td>
                                </tr>
                            <% } %>
                        <% } else { %>
                            <tr>
                                <td colspan="9" style="text-align: center; padding: 3rem; color: var(--text-secondary);">
                                    No feedback records found matching the current filter.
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

    <script src="<%= request.getContextPath() %>/js/main.js"></script>
</body>
</html>
