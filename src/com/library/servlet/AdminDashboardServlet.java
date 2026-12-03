package com.library.servlet;

import com.library.dao.BookDAO;
import com.library.dao.BorrowDAO;
import com.library.dao.UserDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

/**
 * /admin/dashboard -> the six statistic cards for the librarian.
 */
@WebServlet("/admin/dashboard")
public class AdminDashboardServlet extends HttpServlet {

    private BookDAO bookDAO = new BookDAO();
    private UserDAO userDAO = new UserDAO();
    private BorrowDAO borrowDAO = new BorrowDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("totalTitles", bookDAO.countTitles());
            request.setAttribute("totalCopies", bookDAO.sumTotalCopies());
            request.setAttribute("availableCopies", bookDAO.sumAvailableCopies());
            request.setAttribute("totalMembers", userDAO.countMembers());
            request.setAttribute("issuedCount", borrowDAO.countIssued());
            request.setAttribute("overdueCount", borrowDAO.countOverdue());
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        request.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp").forward(request, response);
    }
}
