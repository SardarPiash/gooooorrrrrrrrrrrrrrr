package com.library.servlet;

import com.library.dao.UserDAO;
import com.library.model.User;
import com.library.util.PasswordUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;

/**
 * /profile (every logged-in user)
 *   GET  -> show name, e-mail, phone, role + change password form
 *   POST -> change password (old password must be correct)
 */
@WebServlet("/profile")
public class ProfileServlet extends HttpServlet {

    private UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/views/profile.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User sessionUser = (User) session.getAttribute("user");

        String oldPassword = request.getParameter("oldPassword");
        String newPassword = request.getParameter("newPassword");
        String confirm = request.getParameter("confirmPassword");
        if (oldPassword == null) oldPassword = "";
        if (newPassword == null) newPassword = "";
        if (confirm == null) confirm = "";

        try {
            // read the user again from the DB to get the saved salt + hash
            User dbUser = userDAO.findById(sessionUser.getId());

            if (oldPassword.isEmpty() || newPassword.isEmpty() || confirm.isEmpty()) {
                session.setAttribute("error", "All password fields are required.");
            } else if (!PasswordUtil.checkPassword(oldPassword, dbUser.getSalt(), dbUser.getPasswordHash())) {
                session.setAttribute("error", "Old password is wrong.");
            } else if (newPassword.length() < 6) {
                session.setAttribute("error", "New password must be at least 6 characters.");
            } else if (!newPassword.equals(confirm)) {
                session.setAttribute("error", "New passwords do not match.");
            } else {
                userDAO.changePassword(dbUser.getId(), newPassword);
                session.setAttribute("success", "Password changed successfully.");
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        response.sendRedirect(request.getContextPath() + "/profile");
    }
}
