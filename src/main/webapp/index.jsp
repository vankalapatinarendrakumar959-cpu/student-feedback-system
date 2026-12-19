<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.feedback.model.Student, com.feedback.model.Admin, com.feedback.util.HtmlUtil" %>
<%
    Student currentStudent = (Student) session.getAttribute("currentStudent");
    Admin adminUser = (Admin) session.getAttribute("adminUser");
    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Student Feedback Management System</title>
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
                <% if (currentStudent != null) { %>
                    <li><span class="user-tag"><%= HtmlUtil.escape(currentStudent.getName()) %> (<%= HtmlUtil.escape(currentStudent.getRollNo()) %>)</span></li>
                    <li><a href="<%= request.getContextPath() %>/feedback-form.jsp" class="nav-link">Submit Feedback</a></li>
                    <li><a href="<%= request.getContextPath() %>/feedback?action=history" class="nav-link">My Submissions</a></li>
                    <li><a href="<%= request.getContextPath() %>/logout" class="btn btn-danger btn-sm">Logout</a></li>
                <% } else if (adminUser != null) { %>
                    <li><span class="user-tag">Admin: <%= HtmlUtil.escape(adminUser.getUsername()) %></span></li>
                    <li><a href="<%= request.getContextPath() %>/admin-dashboard" class="nav-link">Dashboard</a></li>
                    <li><a href="<%= request.getContextPath() %>/logout" class="btn btn-danger btn-sm">Logout</a></li>
                <% } else { %>
                    <li><a href="<%= request.getContextPath() %>/student-login.jsp" class="nav-link">Student Login</a></li>
                    <li><a href="<%= request.getContextPath() %>/admin-login.jsp" class="nav-link">Admin Login</a></li>
                <% } %>
            </ul>
        </nav>
    </header>

    <!-- Main Container -->
    <main class="container">

        <% if ("logged_out".equals(msg)) { %>
            <div class="alert alert-success">
                <span>✓ You have been safely logged out. Thank you for your feedback!</span>
            </div>
        <% } %>

        <section class="hero">
            <h1>Student Feedback Management System</h1>
            <p>
                An interactive, MVC-driven platform for collecting structured student feedback on academic curriculum, teaching quality, and campus infrastructure.
            </p>
        </section>

        <!-- Portals Grid -->
        <section class="portal-grid">
            <!-- Student Portal Card -->
            <div class="card">
                <div class="card-icon icon-student">📚</div>
                <h2>Student Portal</h2>
                <p>
                    Log in with your Roll Number to share your feedback for courses, faculty, and academic facilities. Your voice helps shape a better learning environment.
                </p>
                <% if (currentStudent != null) { %>
                    <a href="<%= request.getContextPath() %>/feedback-form.jsp" class="btn btn-primary btn-block">Go to Feedback Form →</a>
                <% } else { %>
                    <div style="display: flex; gap: 0.75rem;">
                        <a href="<%= request.getContextPath() %>/student-login.jsp" class="btn btn-primary" style="flex: 1;">Student Login</a>
                        <a href="<%= request.getContextPath() %>/student-register.jsp" class="btn btn-outline" style="flex: 1;">Register</a>
                    </div>
                <% } %>
            </div>

            <!-- Admin Portal Card -->
            <div class="card">
                <div class="card-icon icon-admin">📊</div>
                <h2>Administrator Portal</h2>
                <p>
                    Secure administrative dashboard to view, filter, and analyze all submitted feedback using PreparedStatement queries and real-time metrics.
                </p>
                <% if (adminUser != null) { %>
                    <a href="<%= request.getContextPath() %>/admin-dashboard" class="btn btn-primary btn-block">Open Admin Dashboard →</a>
                <% } else { %>
                    <a href="<%= request.getContextPath() %>/admin-login.jsp" class="btn btn-outline btn-block">Admin Login →</a>
                <% } %>
            </div>
        </section>

        <!-- Features Showcase -->
        <section style="margin-top: 3.5rem;">
            <h3 style="text-align: center; margin-bottom: 1.5rem; color: var(--dark); font-size: 1.35rem;">Key Architecture Features</h3>
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-icon" style="background: #e0e7ff; color: #4338ca;">🏛️</div>
                    <div class="stat-info">
                        <h3>MVC Pattern</h3>
                        <p>Strict separation of Model (Beans/DAO), View (JSP), and Controller (Servlets)</p>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon" style="background: #dcfce7; color: #15803d;">🔒</div>
                    <div class="stat-info">
                        <h3>JDBC Security</h3>
                        <p>All database queries prepared using SQL PreparedStatements</p>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon" style="background: #fef9c3; color: #a16207;">⏱️</div>
                    <div class="stat-info">
                        <h3>Session Tracking</h3>
                        <p>Secure HttpSession tracking with automatic timeout and cache prevention</p>
                    </div>
                </div>
            </div>
        </section>

    </main>

    <!-- Footer -->
    <footer>
        <p>&copy; 2026 Student Feedback System. Built with Java, JSP, JDBC, and MVC Architecture.</p>
    </footer>

</body>
</html>
