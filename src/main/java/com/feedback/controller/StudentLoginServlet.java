package com.feedback.controller;

import com.feedback.dao.StudentDAO;
import com.feedback.model.Student;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * Handles student login and session creation.
 */
@WebServlet("/student-login")
public class StudentLoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private StudentDAO studentDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        studentDAO = new StudentDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // If already logged in, redirect straight to feedback form
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("currentStudent") != null) {
            response.sendRedirect(request.getContextPath() + "/feedback-form.jsp");
            return;
        }
        request.getRequestDispatcher("/student-login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String rollNo = request.getParameter("rollNo");
        String password = request.getParameter("password");

        if (rollNo == null || rollNo.trim().isEmpty() || password == null || password.trim().isEmpty()) {
            request.setAttribute("errorMessage", "Roll Number and Password are required fields.");
            request.setAttribute("enteredRollNo", rollNo);
            request.getRequestDispatcher("/student-login.jsp").forward(request, response);
            return;
        }

        Student student = studentDAO.authenticate(rollNo.trim(), password);

        if (student != null) {
            // Create a new session or fetch existing
            HttpSession session = request.getSession(true);
            // Session tracking: Store logged-in student JavaBean in session
            session.setAttribute("currentStudent", student);
            // Configure session timeout (30 minutes)
            session.setMaxInactiveInterval(30 * 60);

            // Redirect to Feedback submission form
            response.sendRedirect(request.getContextPath() + "/feedback-form.jsp");
        } else {
            request.setAttribute("errorMessage", "Invalid Roll Number or Password. Please try again.");
            request.setAttribute("enteredRollNo", rollNo);
            request.getRequestDispatcher("/student-login.jsp").forward(request, response);
        }
    }
}
