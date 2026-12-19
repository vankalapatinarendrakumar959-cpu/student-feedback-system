package com.feedback.controller;

import com.feedback.dao.AdminDAO;
import com.feedback.model.Admin;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * Handles admin login and session setup.
 */
@WebServlet("/admin-login")
public class AdminLoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private AdminDAO adminDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        adminDAO = new AdminDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("adminUser") != null) {
            response.sendRedirect(request.getContextPath() + "/admin-dashboard");
            return;
        }
        request.getRequestDispatcher("/admin-login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String username = request.getParameter("username");
        String password = request.getParameter("password");

        if (username == null || username.trim().isEmpty() || password == null || password.trim().isEmpty()) {
            request.setAttribute("errorMessage", "Username and Password are required.");
            request.setAttribute("enteredUsername", username);
            request.getRequestDispatcher("/admin-login.jsp").forward(request, response);
            return;
        }

        Admin admin = adminDAO.authenticate(username.trim(), password);

        if (admin != null) {
            HttpSession session = request.getSession(true);
            // Session tracking for Admin
            session.setAttribute("adminUser", admin);
            session.setMaxInactiveInterval(30 * 60);

            // Redirect to admin dashboard servlet
            response.sendRedirect(request.getContextPath() + "/admin-dashboard");
        } else {
            request.setAttribute("errorMessage", "Invalid Admin credentials. Please check your username and password.");
            request.setAttribute("enteredUsername", username);
            request.getRequestDispatcher("/admin-login.jsp").forward(request, response);
        }
    }
}
