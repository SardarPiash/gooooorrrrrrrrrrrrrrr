package com.library.servlet;

import com.library.dao.BorrowDAO;
import com.library.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

/**
 * /member/dashboard -> borrowed count, overdue count and total fine of the logged-in member.
 */
@WebServlet("/member/dashboard")
public class MemberDashboardServlet extends HttpServlet {

    private BorrowDAO borrowDAO = new BorrowDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute("user");
        try {
            request.setAttribute("borrowedCount", borrowDAO.countActiveByUser(user.getId()));
            request.setAttribute("overdueCount", borrowDAO.countOverdueByUser(user.getId()));
            request.setAttribute("totalFine", borrowDAO.totalFineByUser(user.getId()));
            request.setAttribute("maxBooks", BorrowDAO.MAX_BOOKS);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        request.getRequestDispatcher("/WEB-INF/views/member/dashboard.jsp").forward(request, response);
    }
}
