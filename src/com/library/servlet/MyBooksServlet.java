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
 * /member/my-books -> the member's current books and their borrow history.
 */
@WebServlet("/member/my-books")
public class MyBooksServlet extends HttpServlet {

    private BorrowDAO borrowDAO = new BorrowDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute("user");
        try {
            request.setAttribute("current", borrowDAO.getActiveByUser(user.getId()));
            request.setAttribute("history", borrowDAO.getHistoryByUser(user.getId()));
            request.setAttribute("finePerDay", BorrowDAO.FINE_PER_DAY);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        request.getRequestDispatcher("/WEB-INF/views/member/my-books.jsp").forward(request, response);
    }
}
