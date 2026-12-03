package com.library.filter;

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
 * Runs before EVERY request ("/*").
 * Public pages (landing, login, register, CSS) are allowed for everyone.
 * Every other page needs a logged-in user, otherwise we send them to /login.
 */
@WebFilter("/*")
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        // path inside the app, e.g. "/login" or "/admin/books"
        String path = request.getRequestURI().substring(request.getContextPath().length());

        boolean isPublic = path.equals("/")
                || path.equals("/index.jsp")
                || path.equals("/login")
                || path.equals("/login.jsp")
                || path.equals("/register")
                || path.equals("/register.jsp")
                || path.startsWith("/css/")
                || path.equals("/lms-help-x7q9k2m4.html")    // hidden help page (Bangla guide)
                || path.equals("/lms-help-x7q9k2m4/logs");   // live logs shown on that page

        HttpSession session = request.getSession(false);
        boolean loggedIn = session != null && session.getAttribute("user") != null;

        if (isPublic || loggedIn) {
            chain.doFilter(request, response);     // let the request continue
        } else {
            response.sendRedirect(request.getContextPath() + "/login");
        }
    }
}
