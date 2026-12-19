package com.feedback.filter;

import com.feedback.model.Admin;
import com.feedback.model.Student;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * Authentication and Session Security Filter.
 * Intercepts requests to protected resources:
 * - Prevents unauthorized access to student feedback forms
 * - Prevents unauthorized access to admin dashboard
 * - Disables HTTP browser caching for secured pages
 */
@WebFilter(filterName = "AuthFilter", urlPatterns = {
        "/feedback-form.jsp",
        "/feedback-success.jsp",
        "/my-feedback.jsp",
        "/admin-dashboard",
        "/admin-dashboard.jsp"
})
public class AuthFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        // Initialization if needed
    }

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        // Prevent client-side caching of sensitive pages
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        String uri = request.getRequestURI();
        HttpSession session = request.getSession(false);

        // Check Admin-specific pages
        if (uri.contains("admin-dashboard")) {
            Admin admin = (session != null) ? (Admin) session.getAttribute("adminUser") : null;
            if (admin == null) {
                response.sendRedirect(request.getContextPath() + "/admin-login.jsp?error=unauthorized");
                return;
            }
        }

        // Check Student-specific pages
        if (uri.contains("feedback-form.jsp") || uri.contains("feedback-success.jsp") || uri.contains("my-feedback.jsp")) {
            Student student = (session != null) ? (Student) session.getAttribute("currentStudent") : null;
            if (student == null) {
                response.sendRedirect(request.getContextPath() + "/student-login.jsp?error=unauthorized");
                return;
            }
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
        // Cleanup if needed
    }
}
