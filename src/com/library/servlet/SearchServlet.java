package com.library.servlet;

import com.library.dao.BookDAO;
import com.library.dao.CategoryDAO;
import com.library.util.Validator;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

/**
 * /search?q=java&categoryId=1  (every logged-in user)
 * An empty search shows the whole catalogue.
 */
@WebServlet("/search")
public class SearchServlet extends HttpServlet {

    private BookDAO bookDAO = new BookDAO();
    private CategoryDAO categoryDAO = new CategoryDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String keyword = Validator.clean(request.getParameter("q"));
        int categoryId = Validator.toInt(request.getParameter("categoryId"));

        try {
            request.setAttribute("books", bookDAO.search(keyword, categoryId));
            request.setAttribute("categories", categoryDAO.getAll());
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        request.setAttribute("q", keyword);
        request.setAttribute("categoryId", categoryId);
        request.getRequestDispatcher("/WEB-INF/views/search.jsp").forward(request, response);
    }
}
