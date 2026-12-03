package com.library.servlet;

import com.library.dao.BookDAO;
import com.library.dao.BorrowDAO;
import com.library.dao.UserDAO;
import com.library.model.Book;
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
 * /admin/borrows (admin only)
 *   GET                         -> all books that are out now (overdue in red)
 *   GET  ?action=issue          -> form to issue a book
 *   POST action=issue           -> issue book to member (transaction)
 *   POST action=return&id=7     -> return borrow 7 and calculate fine (transaction)
 */
@WebServlet("/admin/borrows")
public class BorrowServlet extends HttpServlet {

    private BorrowDAO borrowDAO = new BorrowDAO();
    private BookDAO bookDAO = new BookDAO();
    private UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = Validator.clean(request.getParameter("action"));
        try {
            if (action.equals("issue")) {
                request.setAttribute("members", userDAO.getActiveMembers());
                request.setAttribute("books", bookDAO.getAvailableBooks());
                request.setAttribute("maxBooks", BorrowDAO.MAX_BOOKS);
                request.setAttribute("loanDays", BorrowDAO.LOAN_DAYS);
                request.getRequestDispatcher("/WEB-INF/views/admin/issue-form.jsp").forward(request, response);
            } else {
                request.setAttribute("borrows", borrowDAO.getAllActive());
                request.setAttribute("finePerDay", BorrowDAO.FINE_PER_DAY);
                request.getRequestDispatcher("/WEB-INF/views/admin/borrows.jsp").forward(request, response);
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
            if (action.equals("issue")) {
                boolean ok = issue(request);
                if (!ok) {
                    // go back to the issue form so the admin can try again
                    response.sendRedirect(request.getContextPath() + "/admin/borrows?action=issue");
                    return;
                }
            } else if (action.equals("return")) {
                returnBook(request);
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        response.sendRedirect(request.getContextPath() + "/admin/borrows");
    }

    /** Checks the rules, then issues the book. Returns true on success. */
    private boolean issue(HttpServletRequest request) throws SQLException {
        HttpSession session = request.getSession();
        int userId = Validator.toInt(request.getParameter("userId"));
        int bookId = Validator.toInt(request.getParameter("bookId"));

        User member = userDAO.findById(userId);
        Book book = bookDAO.findById(bookId);

        if (member == null || member.isAdmin()) {
            session.setAttribute("error", "Please choose a member.");
            return false;
        }
        if (!member.isActive()) {
            session.setAttribute("error", member.getFullName() + "'s account is deactivated.");
            return false;
        }
        if (book == null) {
            session.setAttribute("error", "Please choose a book.");
            return false;
        }
        if (book.getAvailableCopies() <= 0) {
            session.setAttribute("error", "No copies of \"" + book.getTitle() + "\" are available.");
            return false;
        }
        int holding = borrowDAO.countActiveByUser(userId);
        if (holding >= BorrowDAO.MAX_BOOKS) {
            session.setAttribute("error", member.getFullName() + " already has " + holding
                    + " books. The limit is " + BorrowDAO.MAX_BOOKS + ".");
            return false;
        }

        boolean issued = borrowDAO.issueBook(userId, bookId);
        if (!issued) {
            session.setAttribute("error", "No copies of \"" + book.getTitle() + "\" are available.");
            return false;
        }
        session.setAttribute("success", "\"" + book.getTitle() + "\" issued to " + member.getFullName()
                + ". Due in " + BorrowDAO.LOAN_DAYS + " days.");
        return true;
    }

    private void returnBook(HttpServletRequest request) throws SQLException {
        HttpSession session = request.getSession();
        int borrowId = Validator.toInt(request.getParameter("id"));
        double fine = borrowDAO.returnBook(borrowId);

        if (fine < 0) {
            session.setAttribute("error", "This borrow was not found or is already returned.");
        } else if (fine == 0) {
            session.setAttribute("success", "Book returned on time. No fine.");
        } else {
            session.setAttribute("success", "Book returned late. Fine: " + fine + " BDT.");
        }
    }
}
