package com.library.servlet;

import com.library.dao.BookDAO;
import com.library.dao.CategoryDAO;
import com.library.model.Book;
import com.library.util.Validator;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.time.Year;

/**
 * /admin/books  (admin only)
 *   GET  ?action=list (default) -> table of all books
 *   GET  ?action=add            -> empty form
 *   GET  ?action=edit&id=5      -> form filled with book 5
 *   POST ?action=save           -> insert (no id) or update (with id)
 *   POST ?action=delete&id=5    -> delete book 5
 */
@WebServlet("/admin/books")
public class BookServlet extends HttpServlet {

    private BookDAO bookDAO = new BookDAO();
    private CategoryDAO categoryDAO = new CategoryDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = Validator.clean(request.getParameter("action"));
        try {
            if (action.equals("add")) {
                showForm(request, response, new Book());
            } else if (action.equals("edit")) {
                Book book = bookDAO.findById(Validator.toInt(request.getParameter("id")));
                if (book == null) {
                    request.getSession().setAttribute("error", "Book not found.");
                    response.sendRedirect(request.getContextPath() + "/admin/books");
                    return;
                }
                showForm(request, response, book);
            } else {
                request.setAttribute("books", bookDAO.getAll());
                request.getRequestDispatcher("/WEB-INF/views/admin/books.jsp").forward(request, response);
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = Validator.clean(request.getParameter("action"));
        try {
            if (action.equals("delete")) {
                deleteBook(request);
            } else {
                boolean saved = saveBook(request, response);
                if (!saved) {
                    return;     // the form was shown again with an error
                }
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        // Post/Redirect/Get
        response.sendRedirect(request.getContextPath() + "/admin/books");
    }

    private void showForm(HttpServletRequest request, HttpServletResponse response, Book book)
            throws ServletException, IOException, SQLException {
        request.setAttribute("book", book);
        request.setAttribute("categories", categoryDAO.getAll());
        request.getRequestDispatcher("/WEB-INF/views/admin/book-form.jsp").forward(request, response);
    }

    /** Validates the form and saves it. Returns false if the form had errors. */
    private boolean saveBook(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException, SQLException {
        int id = Validator.toInt(request.getParameter("id"));
        String title = Validator.clean(request.getParameter("title"));
        String author = Validator.clean(request.getParameter("author"));
        String isbn = Validator.clean(request.getParameter("isbn"));
        String categoryText = request.getParameter("categoryId");
        String publisher = Validator.clean(request.getParameter("publisher"));
        String yearText = Validator.clean(request.getParameter("publishYear"));
        String copiesText = Validator.clean(request.getParameter("totalCopies"));

        // put what the admin typed into a Book, so the form can be shown again if needed
        Book book = new Book();
        book.setId(id);
        book.setTitle(title);
        book.setAuthor(author);
        book.setIsbn(isbn);
        book.setCategoryId(Validator.toInt(categoryText));
        book.setPublisher(publisher);
        book.setPublishYear(Validator.toInt(yearText));
        book.setTotalCopies(Validator.toInt(copiesText));

        int thisYear = Year.now().getValue();
        String error = null;

        if (Validator.isEmpty(title) || Validator.isEmpty(author) || Validator.isEmpty(isbn)) {
            error = "Title, author and ISBN are required.";
        } else if (isbn.length() > 20) {
            error = "ISBN can be at most 20 characters.";
        } else if (!Validator.isInteger(categoryText)) {
            error = "Please choose a category.";
        } else if (!Validator.isInteger(yearText) || book.getPublishYear() < 1000 || book.getPublishYear() > thisYear) {
            error = "Year must be a number between 1000 and " + thisYear + ".";
        } else if (!Validator.isInteger(copiesText) || book.getTotalCopies() < 1) {
            error = "Total copies must be 1 or more.";
        } else if (bookDAO.isbnExists(isbn, id)) {
            error = "Another book already has this ISBN.";
        }

        if (error == null && id > 0) {
            // EDIT: keep the number of borrowed copies the same
            Book old = bookDAO.findById(id);
            if (old == null) {
                error = "Book not found.";
            } else {
                int borrowed = old.getTotalCopies() - old.getAvailableCopies();
                if (book.getTotalCopies() < borrowed) {
                    error = "Total copies cannot be less than " + borrowed + " (copies borrowed right now).";
                } else {
                    book.setAvailableCopies(book.getTotalCopies() - borrowed);
                }
            }
        }

        if (error != null) {
            request.setAttribute("error", error);
            showForm(request, response, book);
            return false;
        }

        if (id > 0) {
            bookDAO.update(book);
            request.getSession().setAttribute("success", "Book updated.");
        } else {
            bookDAO.add(book);
            request.getSession().setAttribute("success", "Book added.");
        }
        return true;
    }

    private void deleteBook(HttpServletRequest request) throws SQLException {
        int id = Validator.toInt(request.getParameter("id"));
        Book book = bookDAO.findById(id);
        if (book == null) {
            request.getSession().setAttribute("error", "Book not found.");
        } else if (book.getAvailableCopies() < book.getTotalCopies()) {
            request.getSession().setAttribute("error",
                    "Cannot delete \"" + book.getTitle() + "\": some copies are borrowed right now.");
        } else {
            bookDAO.delete(id);
            request.getSession().setAttribute("success", "Book \"" + book.getTitle() + "\" deleted.");
        }
    }
}
