package com.feedback.controller;

import com.feedback.dao.FeedbackDAO;
import com.feedback.model.Feedback;
import com.feedback.model.Student;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * Servlet for submitting feedback and viewing submission history.
 */
@WebServlet("/feedback")
public class FeedbackServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private FeedbackDAO feedbackDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        feedbackDAO = new FeedbackDAO();
    }

    /**
     * Handles HTTP GET requests.
     * Routes student to feedback submission form or their personal feedback history.
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        Student currentStudent = (session != null) ? (Student) session.getAttribute("currentStudent") : null;

        // Session check: ensure student is authenticated
        if (currentStudent == null) {
            response.sendRedirect(request.getContextPath() + "/student-login.jsp?error=session_expired");
            return;
        }

        String action = request.getParameter("action");
        if ("history".equalsIgnoreCase(action)) {
            // Retrieve history of feedback submitted by this student
            List<Feedback> myFeedbacks = feedbackDAO.getFeedbacksByRollNo(currentStudent.getRollNo());
            request.setAttribute("myFeedbacks", myFeedbacks);
            request.getRequestDispatcher("/my-feedback.jsp").forward(request, response);
        } else {
            // Forward to feedback submission JSP
            request.getRequestDispatcher("/feedback-form.jsp").forward(request, response);
        }
    }

    /**
     * Handles feedback form submission.
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        HttpSession session = request.getSession(false);
        Student currentStudent = (session != null) ? (Student) session.getAttribute("currentStudent") : null;

        if (currentStudent == null) {
            response.sendRedirect(request.getContextPath() + "/student-login.jsp?error=unauthorized");
            return;
        }

        // 1. Retrieve Form Parameters
        String studentName = request.getParameter("studentName");
        String rollNo = request.getParameter("rollNo");
        String course = request.getParameter("course");
        String subject = request.getParameter("subject");
        String ratingStr = request.getParameter("rating");
        String feedbackText = request.getParameter("feedbackText");

        // Fallback to session details if form values are empty or tampered
        if (studentName == null || studentName.trim().isEmpty()) {
            studentName = currentStudent.getName();
        }
        if (rollNo == null || rollNo.trim().isEmpty()) {
            rollNo = currentStudent.getRollNo();
        }
        if (course == null || course.trim().isEmpty()) {
            course = currentStudent.getCourse();
        }

        // 2. Validate Input Parameters
        StringBuilder errorMsg = new StringBuilder();

        if (subject == null || subject.trim().isEmpty()) {
            errorMsg.append("Please specify the Subject or Category. ");
        }

        int rating = 0;
        try {
            rating = Integer.parseInt(ratingStr);
            if (rating < 1 || rating > 5) {
                errorMsg.append("Rating must be between 1 and 5. ");
            }
        } catch (NumberFormatException e) {
            errorMsg.append("Please select a valid rating. ");
        }

        if (feedbackText == null || feedbackText.trim().length() < 10) {
            errorMsg.append("Feedback comments must be at least 10 characters long. ");
        }

        // 3. Handle Validation Failure
        if (errorMsg.length() > 0) {
            request.setAttribute("errorMessage", errorMsg.toString());
            request.setAttribute("prevSubject", subject);
            request.setAttribute("prevRating", ratingStr);
            request.setAttribute("prevFeedback", feedbackText);
            request.getRequestDispatcher("/feedback-form.jsp").forward(request, response);
            return;
        }

        // Encapsulate form data into a Feedback bean
        Feedback feedbackBean = new Feedback();
        feedbackBean.setStudentId(currentStudent.getId());
        feedbackBean.setStudentName(studentName.trim());
        feedbackBean.setRollNo(rollNo.trim());
        feedbackBean.setCourse(course.trim());
        feedbackBean.setSubject(subject.trim());
        feedbackBean.setRating(rating);
        feedbackBean.setFeedbackText(feedbackText.trim());

        // 5. Delegate Business Logic & DB Persistence to FeedbackDAO
        boolean isInserted = feedbackDAO.insertFeedback(feedbackBean);

        if (isInserted) {
            // Store submitted bean in request and forward to success receipt JSP
            request.setAttribute("submittedFeedback", feedbackBean);
            request.getRequestDispatcher("/feedback-success.jsp").forward(request, response);
        } else {
            request.setAttribute("errorMessage", "Database error occurred while saving your feedback. Please try again.");
            request.getRequestDispatcher("/feedback-form.jsp").forward(request, response);
        }
    }
}
