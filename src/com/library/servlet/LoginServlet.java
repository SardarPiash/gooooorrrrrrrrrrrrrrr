package com.library.servlet;

import com.library.dao.UserDAO;
import com.library.model.User;
import com.library.util.Validator;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;

/**
 * GET  /login -> show the login form
 * POST /login -> check e-mail + password, save the user in the session,
 *                and send admin / member to their own dashboard.
 */
@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // already logged in? go straight to the dashboard
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("user") != null) {
            User user = (User) session.getAttribute("user");
            redirectToDashboard(request, response, user);
            return;
        }
        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String email = Validator.clean(request.getParameter("email"));
        String password = Validator.clean(request.getParameter("password"));

        if (Validator.isEmpty(email) || Validator.isEmpty(password)) {
            showError(request, response, "Please enter e-mail and password.", email);
            return;
        }

        try {
            User user = userDAO.login(email, password);

            if (user == null) {
                showError(request, response, "Wrong e-mail or password.", email);
                return;
            }
            if (!user.isActive()) {
                showError(request, response, "Your account is deactivated. Please contact the librarian.", email);
                return;
            }

            // never keep password data in the session
            user.setPasswordHash(null);
            user.setSalt(null);

            HttpSession session = request.getSession(true);
            session.setAttribute("user", user);
            redirectToDashboard(request, response, user);

        } catch (SQLException e) {
            throw new ServletException("Database error during login", e);
        }
    }

    private void showError(HttpServletRequest request, HttpServletResponse response, String message, String email)
            throws ServletException, IOException {
        request.setAttribute("error", message);
        request.setAttribute("email", email);
        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }

    private void redirectToDashboard(HttpServletRequest request, HttpServletResponse response, User user)
            throws IOException {
        if (user.isAdmin()) {
            response.sendRedirect(request.getContextPath() + "/admin/dashboard");
        } else {
            response.sendRedirect(request.getContextPath() + "/member/dashboard");
        }
    }
}
