package com.library.filter;

import com.library.model.User;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * Runs before every "/admin/..." request.
 * Only users with role ADMIN may continue.
 * (It also checks login itself, so it works no matter which filter runs first.)
 */
@WebFilter("/admin/*")
public class AdminFilter implements Filter {

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        HttpSession session = request.getSession(false);
        User user = null;
        if (session != null) {
            user = (User) session.getAttribute("user");
        }

        if (user == null) {
            // not logged in
            response.sendRedirect(request.getContextPath() + "/login");
        } else if (!user.isAdmin()) {
            // logged in, but a member
            session.setAttribute("error", "Access denied: only the librarian can open that page.");
            response.sendRedirect(request.getContextPath() + "/member/dashboard");
        } else {
            chain.doFilter(request, response);
        }
    }
}
