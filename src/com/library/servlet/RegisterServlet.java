package com.library.servlet;

import com.library.dao.UserDAO;
import com.library.util.Validator;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

/**
 * GET  /register -> show the sign-up form
 * POST /register -> check the fields, then create a new MEMBER account
 */
@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/register.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String fullName = Validator.clean(request.getParameter("fullName"));
        String email = Validator.clean(request.getParameter("email"));
        String phone = Validator.clean(request.getParameter("phone"));
        String password = request.getParameter("password");
        String confirm = request.getParameter("confirmPassword");
        if (password == null) password = "";
        if (confirm == null) confirm = "";

        try {
            // ---- server side validation ----
            String error = null;
            if (Validator.isEmpty(fullName) || Validator.isEmpty(email) || Validator.isEmpty(phone)
                    || Validator.isEmpty(password) || Validator.isEmpty(confirm)) {
                error = "All fields are required.";
            } else if (!Validator.isValidEmail(email)) {
                error = "Please enter a valid e-mail address.";
            } else if (password.length() < 6) {
                error = "Password must be at least 6 characters.";
            } else if (!password.equals(confirm)) {
                error = "Passwords do not match.";
            } else if (userDAO.emailExists(email)) {
                error = "This e-mail is already registered.";
            }

            if (error != null) {
                // send the user back to the form, keeping what they typed (except passwords)
                request.setAttribute("error", error);
                request.setAttribute("fullName", fullName);
                request.setAttribute("email", email);
                request.setAttribute("phone", phone);
                request.getRequestDispatcher("/register.jsp").forward(request, response);
                return;
            }

            userDAO.register(fullName, email, phone, password);

            // Post/Redirect/Get with a flash message
            request.getSession().setAttribute("success", "Registration successful. Please log in.");
            response.sendRedirect(request.getContextPath() + "/login");

        } catch (SQLException e) {
            throw new ServletException("Database error during registration", e);
        }
    }
}
