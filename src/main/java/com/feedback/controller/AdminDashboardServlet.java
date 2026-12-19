package com.feedback.controller;

import com.feedback.dao.FeedbackDAO;
import com.feedback.dao.StudentDAO;
import com.feedback.model.Admin;
import com.feedback.model.Feedback;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * Loads feedback records and summary counts for the admin dashboard.
 */
@WebServlet("/admin-dashboard")
public class AdminDashboardServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private FeedbackDAO feedbackDAO;
    private StudentDAO studentDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        feedbackDAO = new FeedbackDAO();
        studentDAO = new StudentDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Session check: ensure Admin is logged in
        HttpSession session = request.getSession(false);
        Admin adminUser = (session != null) ? (Admin) session.getAttribute("adminUser") : null;

        if (adminUser == null) {
            response.sendRedirect(request.getContextPath() + "/admin-login.jsp?error=unauthorized");
            return;
        }

        // Handle course filtering if specified
        String courseFilter = request.getParameter("courseFilter");
        List<Feedback> feedbackList;

        if (courseFilter != null && !courseFilter.trim().isEmpty() && !"ALL".equalsIgnoreCase(courseFilter)) {
            feedbackList = feedbackDAO.getFeedbacksByCourse(courseFilter.trim());
        } else {
            // Retrieve all feedback via PreparedStatement in DAO
            feedbackList = feedbackDAO.getAllFeedbacks();
        }

        // Fetch summary metrics
        int totalFeedbacks = feedbackDAO.getTotalFeedbackCount();
        int totalStudents = studentDAO.getTotalStudentCount();
        double averageRating = feedbackDAO.getAverageRating();

        // Bind attributes to request for JSP rendering
        request.setAttribute("feedbackList", feedbackList);
        request.setAttribute("totalFeedbacks", totalFeedbacks);
        request.setAttribute("totalStudents", totalStudents);
        request.setAttribute("averageRating", averageRating);
        request.setAttribute("selectedCourse", courseFilter);

        // Forward to Presentation Layer (JSP)
        request.getRequestDispatcher("/admin-dashboard.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        Admin adminUser = (session != null) ? (Admin) session.getAttribute("adminUser") : null;

        if (adminUser == null) {
            response.sendRedirect(request.getContextPath() + "/admin-login.jsp?error=unauthorized");
            return;
        }

        String action = request.getParameter("action");
        if ("delete".equalsIgnoreCase(action)) {
            String idStr = request.getParameter("feedbackId");
            try {
                int id = Integer.parseInt(idStr);
                boolean deleted = feedbackDAO.deleteFeedback(id);
                if (deleted) {
                    response.sendRedirect(request.getContextPath() + "/admin-dashboard?msg=deleted");
                    return;
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        response.sendRedirect(request.getContextPath() + "/admin-dashboard");
    }
}
