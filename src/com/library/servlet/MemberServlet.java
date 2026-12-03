package com.library.servlet;

import com.library.dao.UserDAO;
import com.library.model.User;
import com.library.util.Validator;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

/**
 * /admin/members (admin only)
 *   GET                       -> list of members with their current borrow count
 *   POST action=toggle&id=4   -> activate / deactivate member 4
 */
@WebServlet("/admin/members")
public class MemberServlet extends HttpServlet {

    private UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("members", userDAO.getAllMembers());
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        request.getRequestDispatcher("/WEB-INF/views/admin/members.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = Validator.toInt(request.getParameter("id"));
        try {
            User member = userDAO.findById(id);
            if (member == null || member.isAdmin()) {
                request.getSession().setAttribute("error", "Member not found.");
            } else {
                userDAO.toggleActive(id);
                if (member.isActive()) {
                    request.getSession().setAttribute("success", member.getFullName() + " is now deactivated.");
                } else {
                    request.getSession().setAttribute("success", member.getFullName() + " is now active.");
                }
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        response.sendRedirect(request.getContextPath() + "/admin/members");
    }
}
