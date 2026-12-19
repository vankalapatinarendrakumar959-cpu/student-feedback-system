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
 * Controller Servlet for Student Self-Registration.
 */
@WebServlet("/student-register")
public class StudentRegisterServlet extends HttpServlet {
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
        request.getRequestDispatcher("/student-register.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String rollNo = request.getParameter("rollNo");
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String course = request.getParameter("course");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");

        StringBuilder errorMsg = new StringBuilder();

        if (rollNo == null || rollNo.trim().isEmpty()) {
            errorMsg.append("Roll Number is required. ");
        }
        if (name == null || name.trim().isEmpty()) {
            errorMsg.append("Full Name is required. ");
        }
        if (email == null || email.trim().isEmpty()) {
            errorMsg.append("Email is required. ");
        }
        if (course == null || course.trim().isEmpty()) {
            errorMsg.append("Course is required. ");
        }
        if (password == null || password.length() < 6) {
            errorMsg.append("Password must be at least 6 characters long. ");
        } else if (!password.equals(confirmPassword)) {
            errorMsg.append("Passwords do not match. ");
        }

        if (errorMsg.length() == 0) {
            if (studentDAO.isRollNoExists(rollNo.trim())) {
                errorMsg.append("Roll Number already registered. Please login. ");
            } else if (studentDAO.isEmailExists(email.trim())) {
                errorMsg.append("Email address already registered. ");
            }
        }

        if (errorMsg.length() > 0) {
            request.setAttribute("errorMessage", errorMsg.toString());
            request.setAttribute("regRollNo", rollNo);
            request.setAttribute("regName", name);
            request.setAttribute("regEmail", email);
            request.setAttribute("regCourse", course);
            request.getRequestDispatcher("/student-register.jsp").forward(request, response);
            return;
        }

        // Encapsulate in Student JavaBean
        Student newStudent = new Student(rollNo.trim(), name.trim(), email.trim(), course.trim(), password);

        boolean success = studentDAO.registerStudent(newStudent);
        if (success) {
            // Automatically log student in upon registration
            HttpSession session = request.getSession(true);
            session.setAttribute("currentStudent", newStudent);
            session.setMaxInactiveInterval(30 * 60);

            response.sendRedirect(request.getContextPath() + "/feedback-form.jsp?msg=registered");
        } else {
            request.setAttribute("errorMessage", "Registration failed due to a system error. Please try again.");
            request.getRequestDispatcher("/student-register.jsp").forward(request, response);
        }
    }
}
