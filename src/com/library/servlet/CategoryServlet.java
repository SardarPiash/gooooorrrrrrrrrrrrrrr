package com.library.servlet;

import com.library.dao.CategoryDAO;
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
 * /admin/categories (admin only)
 *   GET                       -> list + "add" form
 *   POST action=add&name=...  -> add a category
 *   POST action=delete&id=3   -> delete (only if it has no books)
 */
@WebServlet("/admin/categories")
public class CategoryServlet extends HttpServlet {

    private CategoryDAO categoryDAO = new CategoryDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("categories", categoryDAO.getAll());
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        request.getRequestDispatcher("/WEB-INF/views/admin/categories.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = Validator.clean(request.getParameter("action"));
        HttpSession session = request.getSession();
        try {
            if (action.equals("add")) {
                String name = Validator.clean(request.getParameter("name"));
                if (Validator.isEmpty(name)) {
                    session.setAttribute("error", "Category name is required.");
                } else if (name.length() > 60) {
                    session.setAttribute("error", "Category name can be at most 60 characters.");
                } else if (categoryDAO.nameExists(name)) {
                    session.setAttribute("error", "Category \"" + name + "\" already exists.");
                } else {
                    categoryDAO.add(name);
                    session.setAttribute("success", "Category \"" + name + "\" added.");
                }
            } else if (action.equals("delete")) {
                int id = Validator.toInt(request.getParameter("id"));
                int books = categoryDAO.countBooks(id);
                if (books > 0) {
                    session.setAttribute("error", "Cannot delete: this category still has " + books + " book(s).");
                } else {
                    categoryDAO.delete(id);
                    session.setAttribute("success", "Category deleted.");
                }
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        response.sendRedirect(request.getContextPath() + "/admin/categories");
    }
}
